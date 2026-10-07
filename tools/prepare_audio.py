#!/usr/bin/env python3
"""Trim edge silence and level cached speech locally using macOS afconvert.

Raw ElevenLabs MP3s are preserved. Prepared AAC clips are kept in an ignored
cache until applied; this script makes no speech API requests.
"""
import argparse
from array import array
import hashlib
import json
import math
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import wave

ROOT = Path(__file__).resolve().parents[1]
VERSION = 1


def smooth_pcm(samples, rate):
    if not samples:
        raise ValueError('Empty decoded audio')
    frame = max(1, rate // 100)  # 10 ms analysis frames
    threshold = 32768 * 10 ** (-50 / 20)
    active = []
    for start in range(0, len(samples), frame):
        chunk = samples[start:start + frame]
        rms = math.sqrt(sum(x * x for x in chunk) / len(chunk))
        if rms >= threshold:
            active.append(start)
    if not active:
        raise ValueError('No audible speech in decoded clip')
    padding = int(rate * 0.035)  # Preserve quiet consonants and word endings.
    start = max(0, active[0] - padding)
    end = min(len(samples), active[-1] + frame + padding)
    clipped = samples[start:end]
    rms = math.sqrt(sum(x * x for x in clipped) / len(clipped))
    peak = max(abs(x) for x in clipped)
    # Match short-word average levels while retaining dynamics and headroom.
    gain = min((32768 * 10 ** (-20 / 20)) / rms,
               (32767 * 10 ** (-1.5 / 20)) / peak, 4.0)
    result = array('h', (max(-32768, min(32767, round(x * gain))) for x in clipped))
    fade = min(int(rate * 0.002), len(result) // 2)
    for i in range(fade):
        result[i] = round(result[i] * i / fade)
        result[-1 - i] = round(result[-1 - i] * i / fade)
    return result, {'original_seconds': len(samples) / rate,
                    'prepared_seconds': len(result) / rate,
                    'removed_seconds': (len(samples) - len(result)) / rate,
                    'gain_db': 20 * math.log10(gain)}


def convert(source, target):
    with tempfile.TemporaryDirectory(prefix='sesim-audio-') as folder:
        decoded = Path(folder) / 'decoded.wav'
        prepared = Path(folder) / 'prepared.wav'
        subprocess.run(['afconvert', '-f', 'WAVE', '-d', 'LEI16@44100',
                        str(source), str(decoded)], check=True, capture_output=True)
        with wave.open(str(decoded), 'rb') as reader:
            if reader.getnchannels() != 1 or reader.getsampwidth() != 2:
                raise ValueError('Expected mono 16-bit speech')
            rate = reader.getframerate()
            samples = array('h', reader.readframes(reader.getnframes()))
            if sys.byteorder != 'little':
                samples.byteswap()
        output, stats = smooth_pcm(samples, rate)
        if sys.byteorder != 'little':
            output.byteswap()
        with wave.open(str(prepared), 'wb') as writer:
            writer.setnchannels(1)
            writer.setsampwidth(2)
            writer.setframerate(rate)
            writer.writeframes(output.tobytes())
        staging = target.with_suffix('.tmp.m4a')
        try:
            subprocess.run(['afconvert', '-f', 'm4af', '-d', 'aac', '-b', '128000',
                            '-q', '127', str(prepared), str(staging)],
                           check=True, capture_output=True)
            staging.replace(target)
        finally:
            staging.unlink(missing_ok=True)
        return stats


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=ROOT / 'tools/.elevenlabs-output')
    parser.add_argument('--output', type=Path, default=ROOT / 'tools/.elevenlabs-output/smooth')
    args = parser.parse_args()
    if not shutil.which('afconvert'):
        parser.error('This preparation tool requires macOS afconvert')
    args.output.mkdir(parents=True, exist_ok=True)
    manifest_path = args.output / 'processing.json'
    manifest = json.loads(manifest_path.read_text()) if manifest_path.exists() else {}
    sources = sorted(args.source.glob('*.mp3'))
    changed = 0
    for source in sources:
        digest = hashlib.sha256(source.read_bytes()).hexdigest()
        target = args.output / (source.stem + '.m4a')
        old = manifest.get(source.name, {})
        if target.exists() and old.get('sha256') == digest and old.get('version') == VERSION:
            continue
        stats = convert(source, target)
        manifest[source.name] = {'sha256': digest, 'version': VERSION, **stats}
        # Persist progress so interruption never discards completed processing.
        staging = manifest_path.with_suffix('.json.tmp')
        staging.write_text(json.dumps(manifest, indent=2) + '\n')
        staging.replace(manifest_path)
        changed += 1
        if changed % 50 == 0:
            print(f'Prepared {changed} clips', flush=True)
    print(f'Prepared {changed} new clips; {len(manifest)} cached; raw MP3s preserved.')


if __name__ == '__main__':
    main()
