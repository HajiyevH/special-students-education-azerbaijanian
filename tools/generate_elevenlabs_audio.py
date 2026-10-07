#!/usr/bin/env python3
"""Generate reviewable Azerbaijani audio; the installed app stays offline.

Defaults to a dry run. Credentials are read from the environment, never saved.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor, wait, FIRST_COMPLETED
from urllib.error import HTTPError, URLError
from urllib.parse import quote
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
SEED = ROOT / 'app/assets/data/seed.json'
SAMPLES = ['Mən', 'Alma', 'İstəyirəm', 'Mən alma istəyirəm', 'Su ver']
MVP_WORDS = ['Mən', 'Sən', 'Ev', 'Get', 'Alma', 'İstəyirəm', 'Su', 'Ver', 'Qəzəbli']


def jobs(seed, voice, model, sample=False, mvp=False):
    cards = [c for c in seed['cards'] if not mvp or c['label_az'] in MVP_WORDS]
    ids = {c['id'] for c in cards}
    texts = SAMPLES if sample else list(dict.fromkeys(
        [c['label_az'] for c in cards]
        + [v['form'] for v in seed.get('grammar_variations', [])
           if not mvp or v['word_id'] in ids]
    ))
    return [dict(text=text, filename=hashlib.sha256(
        json.dumps([text, voice, model, 'az', 1.0], ensure_ascii=False).encode()
    ).hexdigest()[:24] + '.mp3') for text in texts]


def request_audio(text, key, voice, model):
    body = json.dumps({
        'text': text, 'model_id': model, 'language_code': 'az',
        'voice_settings': {'stability': 1.0, 'similarity_boost': 0.75},
    }, ensure_ascii=False).encode('utf-8')
    request = Request(
        'https://api.elevenlabs.io/v1/text-to-speech/'
        + quote(voice, safe='') + '?output_format=mp3_44100_128',
        data=body, method='POST',
        headers={'xi-api-key': key, 'Content-Type': 'application/json', 'Accept': 'audio/mpeg'},
    )
    with urlopen(request, timeout=90) as response:
        if 'audio/' not in response.headers.get('Content-Type', ''):
            raise ValueError('The API did not return audio')
        audio = response.read()
    if len(audio) < 100:
        raise ValueError('The API returned an empty audio clip')
    return audio


def generate_audio(selected, output, key, voice, model, workers=1):
    """Bound in-flight requests; preserve successes and never retry paid calls."""
    def generate(job):
        audio = request_audio(job['text'], key, voice, model)
        target = output / job['filename']
        staging = target.with_suffix('.mp3.tmp')
        staging.write_bytes(audio)
        staging.replace(target)
        return job

    remaining = iter(selected)
    completed = 0
    with ThreadPoolExecutor(max_workers=workers) as pool:
        pending = {pool.submit(generate, job) for job in list(selected)[:workers]}
        for _ in range(min(workers, len(selected))):
            next(remaining)
        while pending:
            done, pending = wait(pending, return_when=FIRST_COMPLETED)
            try:
                for future in done:
                    job = future.result()
                    completed += 1
                    print(f'Generated {completed}/{len(selected)}: {job["text"]}', flush=True)
            except BaseException:
                for future in pending:
                    future.cancel()
                raise
            for _ in done:
                job = next(remaining, None)
                if job is not None:
                    pending.add(pool.submit(generate, job))


def apply_audio(seed, plan, output, smooth=False):
    """Only install clips which have been generated for the current text/voice/model."""
    if smooth:
        output = output / 'smooth'
    available = {job['text']: Path(job['filename']).with_suffix('.m4a').name
                 if smooth else job['filename'] for job in plan
                 if (output / (Path(job['filename']).with_suffix('.m4a').name
                               if smooth else job['filename'])).is_file()}
    if not available:
        raise ValueError('No generated clips are available to apply')
    target = ROOT / 'app/assets/audio/elevenlabs'
    target.mkdir(parents=True, exist_ok=True)
    for filename in available.values():
        shutil.copyfile(output / filename, target / filename)
    count = 0
    for rows, text_key in [(seed['cards'], 'label_az'), (seed.get('grammar_variations', []), 'form')]:
        for row in rows:
            if row[text_key] in available:
                row['audio_uri'] = 'asset://audio/elevenlabs/' + available[row[text_key]]
                count += 1
    content = json.dumps(seed, ensure_ascii=False, indent=2) + '\n'
    for target_seed in [SEED, ROOT / 'data/seed.json']:
        staging = target_seed.with_suffix('.json.tmp')
        staging.write_text(content, encoding='utf-8')
        staging.replace(target_seed)
    return count


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--generate', action='store_true', help='Use account credits to generate clips')
    mode.add_argument('--apply', action='store_true', help='Bundle previously generated, reviewed clips')
    mode.add_argument('--dry-run', action='store_true', help='Print the plan without using credits (default)')
    selection = parser.add_mutually_exclusive_group()
    selection.add_argument('--sample', action='store_true', help='Five pronunciation samples, including SOV phrases')
    selection.add_argument('--mvp', action='store_true', help='Only the nine MVP words and all their prepared forms')
    parser.add_argument('--limit', type=int, default=5, help='Maximum clips per generation call; default 5')
    parser.add_argument('--workers', type=int, default=1, help='Concurrent requests (1–4); no automatic retries')
    parser.add_argument('--smooth', action='store_true', help='Apply locally prepared AAC clips instead of raw MP3s')
    parser.add_argument('--voice-id', default=os.environ.get('ELEVENLABS_VOICE_ID', ''))
    parser.add_argument('--model', default='eleven_v3', choices=['eleven_v3'])
    parser.add_argument('--output', type=Path, default=ROOT / 'tools/.elevenlabs-output')
    parser.add_argument('--env-file', type=Path, default=ROOT / '.env', help='Optional ignored local credentials file')
    args = parser.parse_args()
    local = {}
    if args.env_file.is_file():
        for line in args.env_file.read_text(encoding='utf-8').splitlines():
            name, separator, value = line.strip().removeprefix('export ').partition('=')
            if separator and name in {'ELEVENLABS_API_KEY', 'ELEVENLABS_VOICE_ID'}:
                local[name] = value.strip().strip('\"\'')
    args.voice_id = args.voice_id or local.get('ELEVENLABS_VOICE_ID', '')
    if args.limit < 1:
        parser.error('--limit must be positive')
    if not 1 <= args.workers <= 4:
        parser.error('--workers must be between 1 and 4')
    if args.sample and args.apply:
        parser.error('Samples are for review; generate vocabulary before applying it')
    if args.smooth and not args.apply:
        parser.error('--smooth is used with --apply after tools/prepare_audio.py')
    if (args.generate or args.apply) and not args.voice_id:
        parser.error('Set ELEVENLABS_VOICE_ID or pass --voice-id')
    seed = json.loads(SEED.read_text(encoding='utf-8'))
    plan = jobs(seed, args.voice_id, args.model, args.sample, args.mvp)
    if args.apply:
        print(f'Updated {apply_audio(seed, plan, args.output, args.smooth)} audio references. Rebuild the app to bundle them.')
        return
    pending = [job for job in plan if not (args.output / job['filename']).is_file()]
    selected = pending[:args.limit]
    print(f'{len(plan)} unique texts; {len(pending)} uncached; {len(selected)} selected; '
          f'{sum(len(job["text"]) for job in selected)} text characters.')
    for job in selected:
        print(f'  {job["text"]} → {job["filename"]}')
    if not args.generate:
        print('Dry run. No network requests, files changed, or credits used.')
        return
    key = os.environ.get('ELEVENLABS_API_KEY', '') or local.get('ELEVENLABS_API_KEY', '')
    if not key:
        parser.error('Set ELEVENLABS_API_KEY locally; do not paste it into chat')
    args.output.mkdir(parents=True, exist_ok=True)
    generate_audio(selected, args.output, key, args.voice_id, args.model, args.workers)
    manifest = {'voice_id': args.voice_id, 'model': args.model, 'language': 'az', 'clips': plan}
    (args.output / ('mvp.json' if args.mvp else 'samples.json' if args.sample else 'manifest.json')).write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('Clips generated. Listen and review pronunciation before --apply.')


if __name__ == '__main__':
    try:
        main()
    except HTTPError as error:
        # Never print request headers or account credentials.
        print(f'ElevenLabs request failed (HTTP {error.code}). Check the model, voice access, and account credits.', file=sys.stderr)
        sys.exit(1)
    except (URLError, OSError, ValueError) as error:
        print(f'Audio generation failed: {error}', file=sys.stderr)
        sys.exit(1)
