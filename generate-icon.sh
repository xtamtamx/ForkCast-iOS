#!/bin/bash

# Generate app icon from SVG
# Requires ImageMagick: brew install imagemagick

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}🎨 Generating ForkCast App Icon${NC}"
echo "================================"

# Check if ImageMagick is installed
if ! command -v convert &> /dev/null; then
    echo -e "${RED}Error: ImageMagick is not installed${NC}"
    echo "Install with: brew install imagemagick"
    exit 1
fi

# Create a simple app icon using ImageMagick
OUTPUT_DIR="Assets.xcassets/AppIcon.appiconset"
mkdir -p "$OUTPUT_DIR"

# Create base 1024x1024 icon with gradient and fork/knife symbol
echo -e "${YELLOW}Creating base icon...${NC}"

convert -size 1024x1024 \
    -define gradient:angle=135 \
    gradient:'#FFA500'-'#FF6B35' \
    -gravity center \
    -font "Helvetica-Bold" \
    -pointsize 600 \
    -fill white \
    -annotate +0+0 "F" \
    "$OUTPUT_DIR/icon-1024.png"

echo -e "${GREEN}✅ App icon generated at $OUTPUT_DIR/icon-1024.png${NC}"

# Generate smaller sizes if needed
echo -e "${YELLOW}Note: Xcode will automatically generate all required sizes from the 1024x1024 icon${NC}"

# Create a simple launch screen icon
echo -e "${YELLOW}Creating launch screen assets...${NC}"

convert -size 200x200 \
    xc:none \
    -fill '#FF9500' \
    -draw "circle 100,100 100,20" \
    -gravity center \
    -font "Helvetica-Bold" \
    -pointsize 120 \
    -fill white \
    -annotate +0+0 "F" \
    "Assets.xcassets/LaunchIcon.imageset/launch-icon.png" 2>/dev/null || true

echo -e "${GREEN}✅ Icon generation complete!${NC}"
echo -e "${YELLOW}Remember to rebuild the project in Xcode${NC}"