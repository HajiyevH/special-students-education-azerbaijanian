#!/usr/bin/env python3
"""Download missing pictograms with alternative search terms."""
import requests
from pathlib import Path
import time

ARASAAC_API = 'https://api.arasaac.org/api'
ARASAAC_STATIC = 'https://static.arasaac.org/pictograms'
OUT = Path(__file__).parent.parent / 'app' / 'assets' / 'symbols'

def download(search_term, folder, filename):
    url = f'{ARASAAC_API}/pictograms/en/bestsearch/{search_term}'
    try:
        r = requests.get(url, timeout=30)
        if r.status_code == 200:
            data = r.json()
            if data:
                pid = data[0].get('id') or data[0].get('_id')
                img_url = f'{ARASAAC_STATIC}/{pid}/{pid}_500.png'
                img = requests.get(img_url, timeout=30)
                out_path = OUT / folder / filename
                out_path.parent.mkdir(parents=True, exist_ok=True)
                out_path.write_bytes(img.content)
                print(f'OK: {search_term} -> {folder}/{filename}')
                return True
    except Exception as e:
        print(f'FAIL: {search_term} ({e})')
    return False

if __name__ == '__main__':
    # Download missing with alternatives
    download('punch', 'drinks', 'compote.png')
    time.sleep(0.3)
    download('buttermilk', 'drinks', 'ayran.png')
    time.sleep(0.3)
    download('clay', 'toys', 'playdough.png')
    time.sleep(0.3)
    download('done', 'actions', 'finished.png')
    time.sleep(0.3)
    download('brother', 'people', 'sibling.png')
    time.sleep(0.3)
    download('psychologist', 'people', 'therapist.png')
