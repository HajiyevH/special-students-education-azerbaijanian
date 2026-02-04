#!/usr/bin/env python3
import json
import os

# Load seed data
with open('data/seed.json', 'r') as f:
    seed = json.load(f)

cards = seed.get('cards', [])
missing_count = 0
invalid_cards = []

# Check each card's assets
for card in cards:
    card_id = card.get('id')
    image_uri = card.get('image_uri', '')
    audio_uri = card.get('audio_uri', '')
    
    missing_assets = []
    
    # Check image asset
    if image_uri and image_uri.startswith('asset://'):
        asset_path = 'app/assets/' + image_uri.replace('asset://', '')
        if not os.path.exists(asset_path):
            missing_assets.append(image_uri)
    
    # Check audio asset  
    if audio_uri and audio_uri.startswith('asset://'):
        asset_path = 'app/assets/' + audio_uri.replace('asset://', '')
        if not os.path.exists(asset_path):
            missing_assets.append(audio_uri)
    
    if missing_assets:
        missing_count += 1
        invalid_cards.append({'id': card_id, 'missing': missing_assets})

print(f"Total cards in seed: {len(cards)}")
print(f"Cards with missing assets: {missing_count}")
if invalid_cards:
    print(f"\nInvalid cards:")
    for card in invalid_cards[:5]:  # Show first 5
        print(f"  - {card['id']}: {', '.join(card['missing'])}")
    if len(invalid_cards) > 5:
        print(f"  ... and {len(invalid_cards) - 5} more")
