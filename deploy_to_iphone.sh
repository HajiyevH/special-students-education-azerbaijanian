#!/bin/bash

# Deploy to iPhone Script
# This script automatically deploys the AAC app to the connected iPhone
# Author: Auto-generated deployment script
# Date: 2026-02-04

set -e  # Exit on error

echo "🚀 Starting iPhone deployment..."
echo ""

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Navigate to app directory
cd "$(dirname "$0")/app"

# Step 1: Check for connected iPhone
echo -e "${BLUE}Step 1: Checking for connected iPhone...${NC}"

# Get list of devices and find any iOS device (physical iPhone, not simulator)
DEVICE_LINE=$(flutter devices 2>/dev/null | grep -i "ios" | grep -v "Simulator" | head -1)

if [ -z "$DEVICE_LINE" ]; then
    echo -e "${RED}❌ No iPhone connected!${NC}"
    echo ""
    echo "Please:"
    echo "  1. Connect your iPhone via USB cable"
    echo "  2. Unlock the device"
    echo "  3. Trust this computer if prompted"
    echo "  4. Ensure Developer Mode is enabled (Settings > Privacy & Security > Developer Mode)"
    echo ""
    echo "Available devices:"
    flutter devices
    exit 1
fi

# Extract device ID - it's the second field after the bullet (•)
# Format: "Device Name (type) • DEVICE_ID • platform • version"
DEVICE_ID=$(echo "$DEVICE_LINE" | awk -F'•' '{print $2}' | xargs)

if [ -z "$DEVICE_ID" ]; then
    echo -e "${RED}❌ Could not extract device ID${NC}"
    echo "Device line: $DEVICE_LINE"
    exit 1
fi

echo -e "${GREEN}✅ Found iPhone: $DEVICE_ID${NC}"
echo ""

# Step 2: Clean build (optional, uncomment if needed)
# echo -e "${BLUE}Step 2: Cleaning previous build...${NC}"
# flutter clean
# echo -e "${GREEN}✅ Clean complete${NC}"
# echo ""

# Step 3: Get dependencies
echo -e "${BLUE}Step 2: Installing dependencies...${NC}"
flutter pub get
echo -e "${GREEN}✅ Dependencies installed${NC}"
echo ""

# Step 4: Deploy to device
echo -e "${BLUE}Step 3: Building and deploying to iPhone...${NC}"
echo -e "${YELLOW}Note: This may take a few minutes on first run...${NC}"
echo ""

# Run in debug mode by default (faster)
# Use --release flag for production build
if [ "$1" == "--release" ]; then
    echo -e "${YELLOW}Building in RELEASE mode...${NC}"
    flutter run -d "$DEVICE_ID" --release
else
    echo -e "${YELLOW}Building in DEBUG mode (use --release flag for production)...${NC}"
    flutter run -d "$DEVICE_ID"
fi

# Success message
echo ""
echo -e "${GREEN}✅ Deployment complete!${NC}"
echo ""
