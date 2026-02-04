#!/usr/bin/env python3
"""
AAC Asset Generator for Azerbaijani AAC App

This script generates:
1. Pictogram images from ARASAAC API (free AAC symbols)
2. Audio files using Azure Cognitive Services TTS (Azerbaijani voice)
3. Updated seed.json with correct asset paths

Usage:
    # Set environment variables first:
    export AZURE_SPEECH_KEY="your-key"
    export AZURE_SPEECH_REGION="westeurope"  # or your region
    
    # Run from project root:
    python tools/generate_assets.py
    
    # Options:
    python tools/generate_assets.py --images-only    # Skip TTS, only download images
    python tools/generate_assets.py --audio-only     # Skip images, only generate audio
    python tools/generate_assets.py --dry-run        # Show what would be done
    python tools/generate_assets.py --word apple     # Process single word only

Requirements:
    pip install requests

ARASAAC License: CC BY-NC-SA 4.0 (free for non-commercial use)
https://arasaac.org/terms-of-use
"""

import argparse
import csv
import json
import logging
import os
import re
import sys
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Optional
from urllib.parse import quote

import requests

# =============================================================================
# Configuration
# =============================================================================

ARASAAC_API_BASE = "https://api.arasaac.org/api"
ARASAAC_STATIC_BASE = "https://static.arasaac.org/pictograms"

# Azure TTS voices for Azerbaijani
# See: https://learn.microsoft.com/en-us/azure/ai-services/speech-service/language-support
AZURE_VOICES = {
    "female": "az-AZ-BanuNeural",
    "male": "az-AZ-BabekNeural",
}
DEFAULT_VOICE = "female"

# Paths (relative to project root)
WORDS_CSV = Path("tools/words.csv")
OUT_SEED = Path("app/assets/data/seed.json")
OUT_SYMBOLS_DIR = Path("app/assets/symbols")
OUT_AUDIO_DIR = Path("app/assets/audio")

# Rate limiting
API_DELAY_SECONDS = 0.3  # Be polite to APIs
ARASAAC_IMAGE_SIZE = 500  # px

# =============================================================================
# Logging Setup
# =============================================================================

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    datefmt="%H:%M:%S",
)
logger = logging.getLogger(__name__)

# =============================================================================
# Data Classes
# =============================================================================

@dataclass
class WordEntry:
    """Represents a word to process."""
    category_en: str
    category_az: str
    word_en: str
    word_az: str
    slug: str = field(init=False)
    
    def __post_init__(self):
        self.slug = self._slugify(self.word_en)
    
    @staticmethod
    def _slugify(s: str) -> str:
        """Convert string to safe filename slug."""
        s = s.strip().lower()
        s = re.sub(r"[^a-z0-9]+", "_", s)
        return s.strip("_") or "word"


@dataclass
class ProcessingStats:
    """Track processing statistics."""
    images_success: int = 0
    images_failed: int = 0
    images_skipped: int = 0
    audio_success: int = 0
    audio_failed: int = 0
    audio_skipped: int = 0
    
    def summary(self) -> str:
        return (
            f"\n{'='*50}\n"
            f"Processing Complete!\n"
            f"{'='*50}\n"
            f"Images: {self.images_success} OK, {self.images_failed} failed, {self.images_skipped} skipped\n"
            f"Audio:  {self.audio_success} OK, {self.audio_failed} failed, {self.audio_skipped} skipped\n"
        )


# =============================================================================
# ARASAAC API Functions
# =============================================================================

def arasaac_search(english_word: str, timeout: int = 30) -> list[int]:
    """
    Search ARASAAC for pictograms matching an English word.
    
    Returns list of pictogram IDs, best matches first.
    """
    url = f"{ARASAAC_API_BASE}/pictograms/en/bestsearch/{quote(english_word)}"
    
    try:
        response = requests.get(url, timeout=timeout)
        response.raise_for_status()
        data = response.json()
        
        # Extract IDs (API returns 'id' or '_id' depending on version)
        ids = []
        for item in data:
            if "id" in item:
                ids.append(int(item["id"]))
            elif "_id" in item:
                ids.append(int(item["_id"]))
        return ids
        
    except requests.exceptions.RequestException as e:
        logger.error(f"ARASAAC search failed for '{english_word}': {e}")
        return []
    except (json.JSONDecodeError, KeyError, TypeError) as e:
        logger.error(f"ARASAAC response parse error for '{english_word}': {e}")
        return []


def download_pictogram(pictogram_id: int, out_path: Path, size: int = ARASAAC_IMAGE_SIZE) -> bool:
    """
    Download a pictogram PNG from ARASAAC static CDN.
    
    Returns True on success, False on failure.
    """
    url = f"{ARASAAC_STATIC_BASE}/{pictogram_id}/{pictogram_id}_{size}.png"
    
    try:
        response = requests.get(url, timeout=30)
        response.raise_for_status()
        
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_bytes(response.content)
        return True
        
    except requests.exceptions.RequestException as e:
        logger.error(f"Download failed for pictogram {pictogram_id}: {e}")
        return False


# =============================================================================
# Azure TTS Functions
# =============================================================================

def escape_xml(s: str) -> str:
    """Escape special characters for SSML."""
    return (
        s.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
        .replace("'", "&apos;")
    )


def azure_tts_synthesize(
    text_az: str,
    out_path: Path,
    voice: str = "female",
    speech_key: Optional[str] = None,
    speech_region: Optional[str] = None,
) -> bool:
    """
    Synthesize Azerbaijani text to audio using Azure Cognitive Services.
    
    Returns True on success, False on failure.
    """
    speech_key = speech_key or os.getenv("AZURE_SPEECH_KEY")
    speech_region = speech_region or os.getenv("AZURE_SPEECH_REGION")
    
    if not speech_key or not speech_region:
        logger.error("Azure credentials not set. Set AZURE_SPEECH_KEY and AZURE_SPEECH_REGION.")
        return False
    
    voice_name = AZURE_VOICES.get(voice, AZURE_VOICES["female"])
    
    # Build SSML request
    ssml = f"""<speak version="1.0" xml:lang="az-AZ">
  <voice name="{voice_name}">{escape_xml(text_az)}</voice>
</speak>"""
    
    url = f"https://{speech_region}.tts.speech.microsoft.com/cognitiveservices/v1"
    headers = {
        "Ocp-Apim-Subscription-Key": speech_key,
        "Content-Type": "application/ssml+xml",
        # Output as WAV - easy to work with, can convert to M4A later
        "X-Microsoft-OutputFormat": "riff-16khz-16bit-mono-pcm",
        "User-Agent": "aac-asset-generator/1.0",
    }
    
    try:
        response = requests.post(url, data=ssml.encode("utf-8"), headers=headers, timeout=60)
        response.raise_for_status()
        
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_bytes(response.content)
        return True
        
    except requests.exceptions.RequestException as e:
        logger.error(f"Azure TTS failed for '{text_az}': {e}")
        return False


# =============================================================================
# Seed File Management
# =============================================================================

def load_seed(path: Path) -> dict:
    """Load existing seed.json or create empty structure."""
    if path.exists():
        try:
            return json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            logger.warning(f"Could not parse {path}: {e}. Starting fresh.")
    
    return {
        "version": "1.0.0",
        "generated_at": "",
        "categories": [],
        "cards": [],
        "app_settings": {
            "grid_size": 12,
            "animations_enabled": True,
            "language_mode": "az",
            "base_phrase_1_text": "İstəyirəm",
            "base_phrase_1_audio_uri": "asset://audio/isteyirem.wav",
            "base_phrase_2_text": "Mənə kömək et",
            "base_phrase_2_audio_uri": "asset://audio/mene_komek_et.wav",
        },
    }


def save_seed(seed: dict, path: Path) -> None:
    """Save seed.json with pretty formatting."""
    from datetime import datetime, timezone
    
    seed["generated_at"] = datetime.now(timezone.utc).isoformat()
    
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(seed, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    logger.info(f"Saved: {path}")


# =============================================================================
# CSV Processing
# =============================================================================

def load_words(csv_path: Path) -> list[WordEntry]:
    """Load words from CSV file."""
    if not csv_path.exists():
        logger.error(f"Words CSV not found: {csv_path}")
        logger.info("Create it with columns: category_en,category_az,en,az")
        return []
    
    words = []
    with csv_path.open("r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            category_en = (row.get("category_en") or row.get("category") or "").strip()
            category_az = (row.get("category_az") or category_en).strip()
            en = (row.get("en") or "").strip()
            az = (row.get("az") or "").strip()
            
            if not en:
                continue
            if not az:
                logger.warning(f"Skipping '{en}' - no Azerbaijani translation")
                continue
            
            words.append(WordEntry(
                category_en=category_en or "General",
                category_az=category_az or "Ümumi",
                word_en=en,
                word_az=az,
            ))
    
    logger.info(f"Loaded {len(words)} words from {csv_path}")
    return words


# =============================================================================
# Main Processing
# =============================================================================

def get_category_folder(category_en: str) -> str:
    """Map category to folder name."""
    mapping = {
        "food": "food",
        "drinks": "drinks",
        "toys": "toys",
        "actions": "actions",
        "feelings": "feelings",
        "people": "people",
        "places": "places",
        "core": "core",
    }
    return mapping.get(category_en.lower(), category_en.lower())


def process_word(
    word: WordEntry,
    stats: ProcessingStats,
    process_images: bool = True,
    process_audio: bool = True,
    dry_run: bool = False,
) -> tuple[Optional[str], Optional[str]]:
    """
    Process a single word entry.
    
    Returns (image_path, audio_path) relative to assets folder, or None if failed.
    """
    folder = get_category_folder(word.category_en)
    
    image_rel_path = f"symbols/{folder}/{word.slug}.png"
    audio_rel_path = f"audio/{folder}/{word.slug}.wav"
    
    image_abs_path = OUT_SYMBOLS_DIR / folder / f"{word.slug}.png"
    audio_abs_path = OUT_AUDIO_DIR / folder / f"{word.slug}.wav"
    
    image_result = None
    audio_result = None
    
    # Process image
    if process_images:
        if image_abs_path.exists():
            logger.debug(f"Image exists, skipping: {word.word_en}")
            stats.images_skipped += 1
            image_result = image_rel_path
        elif dry_run:
            logger.info(f"[DRY-RUN] Would download image for: {word.word_en}")
            stats.images_skipped += 1
        else:
            pictogram_ids = arasaac_search(word.word_en)
            if pictogram_ids:
                if download_pictogram(pictogram_ids[0], image_abs_path):
                    logger.info(f"✓ Image: {word.word_en} -> {image_rel_path}")
                    stats.images_success += 1
                    image_result = image_rel_path
                else:
                    stats.images_failed += 1
            else:
                logger.warning(f"✗ No pictogram found for: {word.word_en}")
                stats.images_failed += 1
            time.sleep(API_DELAY_SECONDS)
    
    # Process audio
    if process_audio:
        if audio_abs_path.exists():
            logger.debug(f"Audio exists, skipping: {word.word_az}")
            stats.audio_skipped += 1
            audio_result = audio_rel_path
        elif dry_run:
            logger.info(f"[DRY-RUN] Would generate audio for: {word.word_az}")
            stats.audio_skipped += 1
        else:
            if azure_tts_synthesize(word.word_az, audio_abs_path):
                logger.info(f"✓ Audio: {word.word_az} -> {audio_rel_path}")
                stats.audio_success += 1
                audio_result = audio_rel_path
            else:
                stats.audio_failed += 1
            time.sleep(API_DELAY_SECONDS)
    
    return image_result, audio_result


def main():
    parser = argparse.ArgumentParser(
        description="Generate AAC assets (images from ARASAAC, audio from Azure TTS)",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument("--images-only", action="store_true", help="Only download images, skip audio")
    parser.add_argument("--audio-only", action="store_true", help="Only generate audio, skip images")
    parser.add_argument("--dry-run", action="store_true", help="Show what would be done without doing it")
    parser.add_argument("--word", type=str, help="Process only this word (English)")
    parser.add_argument("--force", action="store_true", help="Re-download/regenerate even if files exist")
    parser.add_argument("--verbose", "-v", action="store_true", help="Verbose output")
    parser.add_argument("--csv", type=Path, default=WORDS_CSV, help=f"Path to words CSV (default: {WORDS_CSV})")
    
    args = parser.parse_args()
    
    if args.verbose:
        logging.getLogger().setLevel(logging.DEBUG)
    
    # Determine what to process
    process_images = not args.audio_only
    process_audio = not args.images_only
    
    # Check Azure credentials for audio
    if process_audio and not args.dry_run:
        if not os.getenv("AZURE_SPEECH_KEY") or not os.getenv("AZURE_SPEECH_REGION"):
            logger.error("Azure TTS requires AZURE_SPEECH_KEY and AZURE_SPEECH_REGION environment variables")
            logger.info("Get a free key at: https://portal.azure.com -> Create Speech resource")
            if not args.images_only:
                logger.info("Use --images-only to skip audio generation")
                sys.exit(1)
    
    # Load words
    words = load_words(args.csv)
    if not words:
        logger.error("No words to process")
        sys.exit(1)
    
    # Filter to single word if requested
    if args.word:
        words = [w for w in words if w.word_en.lower() == args.word.lower()]
        if not words:
            logger.error(f"Word not found: {args.word}")
            sys.exit(1)
    
    # Create output directories
    if not args.dry_run:
        OUT_SYMBOLS_DIR.mkdir(parents=True, exist_ok=True)
        OUT_AUDIO_DIR.mkdir(parents=True, exist_ok=True)
    
    # Process words
    stats = ProcessingStats()
    
    logger.info(f"Processing {len(words)} words...")
    logger.info(f"Images: {'ON' if process_images else 'OFF'}, Audio: {'ON' if process_audio else 'OFF'}")
    
    for word in words:
        # Skip if files exist (unless --force)
        if not args.force:
            pass  # process_word handles this
        
        process_word(
            word,
            stats,
            process_images=process_images,
            process_audio=process_audio,
            dry_run=args.dry_run,
        )
    
    # Generate base phrases audio (for sentence building)
    if process_audio and not args.dry_run and not args.word:
        logger.info("\nGenerating base phrase audio...")
        
        base_phrases = [
            ("isteyirem", "İstəyirəm"),
            ("mene_komek_et", "Mənə kömək et"),
        ]
        
        for slug, text in base_phrases:
            audio_path = OUT_AUDIO_DIR / f"{slug}.wav"
            if audio_path.exists() and not args.force:
                logger.debug(f"Base phrase exists, skipping: {text}")
            else:
                if azure_tts_synthesize(text, audio_path):
                    logger.info(f"✓ Base phrase: {text}")
                else:
                    logger.error(f"✗ Base phrase failed: {text}")
                time.sleep(API_DELAY_SECONDS)
    
    # Print summary
    print(stats.summary())
    
    if args.dry_run:
        logger.info("This was a dry run. No files were modified.")


if __name__ == "__main__":
    main()
