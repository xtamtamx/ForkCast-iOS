#!/bin/bash

# Generate app icon and launch screen assets for iOS
# Requires ImageMagick and librsvg

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}🎨 Generating ForkCast App Assets${NC}"
echo "================================"

# Check dependencies
if ! command -v convert &> /dev/null; then
    echo -e "${RED}Error: ImageMagick is not installed${NC}"
    echo "Install with: brew install imagemagick"
    exit 1
fi

if ! command -v rsvg-convert &> /dev/null; then
    echo -e "${YELLOW}Warning: librsvg not installed, using ImageMagick for SVG${NC}"
    echo "For better quality, install with: brew install librsvg"
fi

# Paths
LOGO_SVG="/Volumes/Satechi/Code/forkcast/Forkcast-logo.svg"
ASSETS_DIR="/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/Assets.xcassets"
ICON_DIR="$ASSETS_DIR/AppIcon.appiconset"
LAUNCH_DIR="$ASSETS_DIR/LaunchImage.imageset"

# Create directories
mkdir -p "$ICON_DIR"
mkdir -p "$LAUNCH_DIR"

# Generate App Icon (1024x1024)
echo -e "${YELLOW}Generating app icon...${NC}"

if command -v rsvg-convert &> /dev/null; then
    # Use rsvg-convert for better SVG rendering
    rsvg-convert -w 1024 -h 1024 "$LOGO_SVG" -o "$ICON_DIR/icon-1024.png"
else
    # Fallback to ImageMagick
    convert -background none -resize 1024x1024 "$LOGO_SVG" "$ICON_DIR/icon-1024.png"
fi

# Add background if needed (iOS requires opaque icons)
convert "$ICON_DIR/icon-1024.png" \
    -background white \
    -alpha remove \
    -alpha off \
    "$ICON_DIR/icon-1024.png"

echo -e "${GREEN}✅ App icon generated${NC}"

# Generate Launch Screen
echo -e "${YELLOW}Creating launch screen...${NC}"

# Create a gradient background with logo for launch screen
# Using the orange gradient from the app
convert -size 1125x2436 \
    -define gradient:angle=135 \
    'gradient:#FFA500-#FF6B35' \
    "$LAUNCH_DIR/launch-bg.png"

# Add logo to center of launch screen
if [ -f "$LOGO_SVG" ]; then
    # Convert SVG to PNG with transparency
    if command -v rsvg-convert &> /dev/null; then
        rsvg-convert -w 300 -h 300 "$LOGO_SVG" -o "$LAUNCH_DIR/logo-temp.png"
    else
        convert -background none -resize 300x300 "$LOGO_SVG" "$LAUNCH_DIR/logo-temp.png"
    fi
    
    # Composite logo onto gradient background
    convert "$LAUNCH_DIR/launch-bg.png" \
        "$LAUNCH_DIR/logo-temp.png" \
        -gravity center \
        -composite \
        "$LAUNCH_DIR/launch-screen.png"
    
    # Clean up temp file
    rm "$LAUNCH_DIR/logo-temp.png"
else
    # Fallback: Create launch screen with text
    convert -size 1125x2436 \
        -define gradient:angle=135 \
        'gradient:#FFA500-#FF6B35' \
        -gravity center \
        -font "Helvetica-Bold" \
        -pointsize 120 \
        -fill white \
        -annotate +0-100 "ForkCast" \
        -font "Helvetica" \
        -pointsize 40 \
        -annotate +0+50 "Stop arguing about dinner" \
        "$LAUNCH_DIR/launch-screen.png"
fi

# Create different sizes for various devices
echo -e "${YELLOW}Creating launch screen sizes...${NC}"

# iPhone sizes
convert "$LAUNCH_DIR/launch-screen.png" -resize 750x1334! "$LAUNCH_DIR/launch-screen-750x1334.png"
convert "$LAUNCH_DIR/launch-screen.png" -resize 828x1792! "$LAUNCH_DIR/launch-screen-828x1792.png"
convert "$LAUNCH_DIR/launch-screen.png" -resize 1125x2436! "$LAUNCH_DIR/launch-screen-1125x2436.png"
convert "$LAUNCH_DIR/launch-screen.png" -resize 1170x2532! "$LAUNCH_DIR/launch-screen-1170x2532.png"
convert "$LAUNCH_DIR/launch-screen.png" -resize 1284x2778! "$LAUNCH_DIR/launch-screen-1284x2778.png"

# Create Contents.json for launch image
cat > "$LAUNCH_DIR/Contents.json" << EOF
{
  "images" : [
    {
      "filename" : "launch-screen.png",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "launch-screen.png",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "launch-screen.png",
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF

echo -e "${GREEN}✅ Launch screen created${NC}"

# Clean up temporary files
rm -f "$LAUNCH_DIR/launch-bg.png" 2>/dev/null || true

echo "================================"
echo -e "${GREEN}✅ All assets generated successfully!${NC}"
echo -e "${YELLOW}Rebuild the app in Xcode to see the new icon and launch screen${NC}"