#!/usr/bin/env python3
"""
Update seed.json asset paths based on generated assets.

This script scans the generated assets and updates seed.json with correct paths.
Run this after generate_assets.py to sync the seed file.

Usage:
    python tools/update_seed_paths.py
"""

import json
from pathlib import Path

PROJECT_ROOT = Path(__file__).parent.parent
SEED_PATH = PROJECT_ROOT / "app" / "assets" / "data" / "seed.json"
SYMBOLS_DIR = PROJECT_ROOT / "app" / "assets" / "symbols"
AUDIO_DIR = PROJECT_ROOT / "app" / "assets" / "audio"
WORDS_CSV = PROJECT_ROOT / "tools" / "words.csv"

# Map category IDs to folder names
CATEGORY_FOLDERS = {
    "cat-001-food": "food",
    "cat-002-drinks": "drinks",
    "cat-003-toys": "toys",
    "cat-004-actions": "actions",
    "cat-005-feelings": "feelings",
    "cat-006-people": "people",
    "cat-007-places": "places",
}

# Map card IDs to English words (for finding generated files)
CARD_WORDS = {
    # Core
    "card-010-more-food": "more",
    "card-020-more-drinks": "more",
    "card-049-yes": "yes",
    "card-050-no": "no",
    # Food
    "card-001-apple": "apple",
    "card-002-bread": "bread",
    "card-003-banana": "banana",
    "card-004-cookie": "cookie",
    "card-005-rice": "rice",
    "card-006-cheese": "cheese",
    "card-007-egg": "egg",
    "card-008-soup": "soup",
    "card-009-meat": "meat",
    # Drinks
    "card-011-water": "water",
    "card-012-juice": "juice",
    "card-013-milk": "milk",
    "card-014-tea": "tea",
    "card-015-compote": "compote",
    "card-016-ayran": "ayran",
    "card-017-lemonade": "lemonade",
    "card-018-hot-chocolate": "hot_chocolate",
    "card-019-yogurt": "yogurt",
    # Toys
    "card-021-ball": "ball",
    "card-022-doll": "doll",
    "card-023-car": "car",
    "card-024-blocks": "blocks",
    "card-025-puzzle": "puzzle",
    "card-026-book": "book",
    "card-027-crayons": "crayons",
    "card-028-playdough": "playdough",
    "card-029-tablet": "tablet",
    "card-030-bubbles": "bubbles",
    # Actions
    "card-031-want": "want",
    "card-032-help": "help",
    "card-033-stop": "stop",
    "card-034-go": "go",
    "card-035-finished": "finished",
    "card-036-play": "play",
    "card-037-eat": "eat",
    "card-038-drink": "drink",
    "card-039-sleep": "sleep",
    "card-040-look": "look",
    # Feelings
    "card-041-happy": "happy",
    "card-042-sad": "sad",
    "card-043-angry": "angry",
    "card-044-scared": "scared",
    "card-045-tired": "tired",
    "card-046-sick": "sick",
    "card-047-hungry": "hungry",
    "card-048-thirsty": "thirsty",
    # People
    "card-051-mom": "mom",
    "card-052-dad": "dad",
    "card-053-teacher": "teacher",
    "card-054-friend": "friend",
    "card-055-grandma": "grandma",
    "card-056-grandpa": "grandpa",
    "card-057-sibling": "sibling",
    "card-058-doctor": "doctor",
    "card-059-therapist": "therapist",
    "card-060-me": "me",
    # Places
    "card-061-school": "school",
    "card-062-home": "home",
    "card-063-bathroom": "bathroom",
    "card-064-kitchen": "kitchen",
    "card-065-bedroom": "bedroom",
    "card-066-playground": "playground",
    "card-067-car-place": "car",
    "card-068-store": "store",
    "card-069-park": "park",
    "card-070-outside": "outside",
}


def get_folder_for_card(card_id: str, category_id: str) -> str:
    """Determine the folder for a card based on its ID or category."""
    # Special cases for core symbols
    if card_id in ("card-049-yes", "card-050-no", "card-010-more-food", "card-020-more-drinks"):
        return "core"
    return CATEGORY_FOLDERS.get(category_id, "other")


def main():
    # Load seed
    seed = json.loads(SEED_PATH.read_text(encoding="utf-8"))
    
    updates = 0
    
    for card in seed["cards"]:
        card_id = card["id"]
        category_id = card["category_id"]
        
        if card_id not in CARD_WORDS:
            print(f"⚠ Unknown card ID: {card_id}")
            continue
        
        word = CARD_WORDS[card_id]
        folder = get_folder_for_card(card_id, category_id)
        
        # Check for image
        image_path = SYMBOLS_DIR / folder / f"{word}.png"
        if image_path.exists():
            new_image_uri = f"asset://symbols/{folder}/{word}.png"
            if card["image_uri"] != new_image_uri:
                card["image_uri"] = new_image_uri
                updates += 1
        
        # Check for audio
        audio_path = AUDIO_DIR / folder / f"{word}.wav"
        if audio_path.exists():
            new_audio_uri = f"asset://audio/{folder}/{word}.wav"
            if card["audio_uri"] != new_audio_uri:
                card["audio_uri"] = new_audio_uri
                updates += 1
    
    # Update base phrases
    if (AUDIO_DIR / "isteyirem.wav").exists():
        seed["app_settings"]["base_phrase_1_audio_uri"] = "asset://audio/isteyirem.wav"
    if (AUDIO_DIR / "mene_komek_et.wav").exists():
        seed["app_settings"]["base_phrase_2_audio_uri"] = "asset://audio/mene_komek_et.wav"
    
    # Save
    SEED_PATH.write_text(
        json.dumps(seed, ensure_ascii=False, indent=2),
        encoding="utf-8"
    )
    
    print(f"✓ Updated {updates} paths in seed.json")


if __name__ == "__main__":
    main()
