# AAC Asset Generation Tools

This directory contains tools for generating assets for the Azerbaijani AAC app.

## generate_assets.py

Automatically downloads pictogram images from ARASAAC and generates Azerbaijani audio using Azure Text-to-Speech.

### Prerequisites

```bash
# Install Python dependencies
pip install requests

# Set up Azure Speech Service (for audio generation)
# 1. Create a Speech resource at https://portal.azure.com
# 2. Get your key and region from the resource's "Keys and Endpoint" page
export AZURE_SPEECH_KEY="your-subscription-key"
export AZURE_SPEECH_REGION="westeurope"  # or your region
```

### Usage

```bash
# From project root directory:

# Full run - download images AND generate audio
python tools/generate_assets.py

# Download images only (no Azure account needed)
python tools/generate_assets.py --images-only

# Generate audio only (if you have images already)
python tools/generate_assets.py --audio-only

# Preview what would happen without making changes
python tools/generate_assets.py --dry-run

# Process a single word (for testing)
python tools/generate_assets.py --word apple

# Force re-download even if files exist
python tools/generate_assets.py --force

# Verbose output
python tools/generate_assets.py -v
```

### Data Files

- `words.csv` - Source file listing all words with English and Azerbaijani translations
- Columns: `category_en`, `category_az`, `en`, `az`

### Output Structure

```
app/assets/
├── symbols/
│   ├── core/       # yes.png, no.png, more.png
│   ├── food/       # apple.png, bread.png, ...
│   ├── drinks/     # water.png, juice.png, ...
│   ├── toys/       # ball.png, doll.png, ...
│   ├── actions/    # want.png, help.png, ...
│   ├── feelings/   # happy.png, sad.png, ...
│   ├── people/     # mom.png, dad.png, ...
│   └── places/     # school.png, home.png, ...
└── audio/
    ├── isteyirem.wav           # Base phrase: "İstəyirəm"
    ├── mene_komek_et.wav       # Base phrase: "Mənə kömək et"
    ├── core/       # beli.wav, xeyr.wav, ...
    ├── food/       # alma.wav, corek.wav, ...
    └── ...
```

### Licenses

- **ARASAAC Pictograms**: [CC BY-NC-SA 4.0](https://arasaac.org/terms-of-use)
  - Free for non-commercial use
  - Must provide attribution: "Pictographic symbols used are the property of the Government of Aragón and have been created by Sergio Palao for ARASAAC"
  
- **Azure TTS**: Pay-per-use, see [Azure pricing](https://azure.microsoft.com/pricing/details/cognitive-services/speech-services/)
  - Free tier: 500,000 characters/month

### Troubleshooting

**No pictogram found for a word:**
- Try a synonym in the CSV (e.g., "washroom" instead of "bathroom")
- ARASAAC has best coverage for common AAC vocabulary

**Azure TTS fails:**
- Check your API key and region are correct
- Verify your subscription is active
- Check quota limits

**Images are too large:**
- Default size is 500px. Edit `ARASAAC_IMAGE_SIZE` in the script to reduce.
