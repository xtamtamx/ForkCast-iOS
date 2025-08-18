#!/bin/bash

# Generate app icon and launch screen using macOS built-in tools
set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}🎨 Generating ForkCast App Assets (macOS)${NC}"
echo "================================"

# Paths
LOGO_SVG="/Volumes/Satechi/Code/forkcast/Forkcast-logo.svg"
LOGO_PNG="/Volumes/Satechi/Code/forkcast/public/icons/icon-512x512.png"
ASSETS_DIR="/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/Assets.xcassets"
ICON_DIR="$ASSETS_DIR/AppIcon.appiconset"
LAUNCH_DIR="$ASSETS_DIR/LaunchScreen.imageset"

# Create directories
mkdir -p "$ICON_DIR"
mkdir -p "$LAUNCH_DIR"

# First, check if we have a PNG version of the logo
if [ -f "$LOGO_PNG" ]; then
    echo -e "${YELLOW}Using existing PNG logo...${NC}"
    
    # Create 1024x1024 app icon from the PNG
    sips -z 1024 1024 "$LOGO_PNG" --out "$ICON_DIR/icon-1024.png"
    
    echo -e "${GREEN}✅ App icon generated${NC}"
else
    echo -e "${YELLOW}No PNG found, creating placeholder icon...${NC}"
    
    # Create a simple orange icon with "F" using Python
    python3 << 'EOF'
from PIL import Image, ImageDraw, ImageFont
import os

# Create orange gradient-like background
img = Image.new('RGB', (1024, 1024), '#FF9500')
draw = ImageDraw.Draw(img)

# Draw a slightly darker orange circle in center
center = 512
radius = 400
for i in range(radius, 0, -1):
    alpha = i / radius
    color = tuple([int(255 * (0.9 + 0.1 * alpha)), int(149 * (0.9 + 0.1 * alpha)), 0])
    draw.ellipse([center-i, center-i, center+i, center+i], fill=color)

# Add "F" text in white
try:
    # Try to use a nice font
    font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 500)
except:
    font = ImageFont.load_default()

# Calculate text position to center it
text = "F"
bbox = draw.textbbox((0, 0), text, font=font)
text_width = bbox[2] - bbox[0]
text_height = bbox[3] - bbox[1]
position = ((1024 - text_width) / 2, (1024 - text_height) / 2 - 50)

draw.text(position, text, fill='white', font=font)

# Save the icon
output_path = "/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/Assets.xcassets/AppIcon.appiconset/icon-1024.png"
img.save(output_path, 'PNG')
print(f"Created icon at {output_path}")
EOF
fi

# Create Launch Screen
echo -e "${YELLOW}Creating launch screen...${NC}"

# Create launch screen using Python PIL
python3 << 'EOF'
from PIL import Image, ImageDraw, ImageFont
import os

# Standard iPhone 14 Pro size
width, height = 1170, 2532

# Create gradient background
img = Image.new('RGB', (width, height), '#FF9500')
draw = ImageDraw.Draw(img)

# Create gradient effect
for i in range(height):
    # Gradient from #FFA500 to #FF6B35
    ratio = i / height
    r = int(255 * (1 - ratio * 0.1))
    g = int(165 - (165 - 107) * ratio)
    b = int(0 + 53 * ratio)
    draw.rectangle([0, i, width, i+1], fill=(r, g, b))

# Add center logo/text
try:
    font_large = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 120)
    font_small = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 40)
except:
    font_large = ImageFont.load_default()
    font_small = ImageFont.load_default()

# Draw ForkCast text
text = "ForkCast"
bbox = draw.textbbox((0, 0), text, font=font_large)
text_width = bbox[2] - bbox[0]
text_height = bbox[3] - bbox[1]
x = (width - text_width) / 2
y = (height - text_height) / 2 - 100

draw.text((x, y), text, fill='white', font=font_large)

# Draw tagline
tagline = "Stop arguing about dinner"
bbox = draw.textbbox((0, 0), tagline, font=font_small)
text_width = bbox[2] - bbox[0]
x = (width - text_width) / 2
y = y + text_height + 50

draw.text((x, y), tagline, fill='white', font=font_small)

# Save the launch screen
output_dir = "/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/Assets.xcassets/LaunchScreen.imageset"
os.makedirs(output_dir, exist_ok=True)
output_path = f"{output_dir}/launch-screen.png"
img.save(output_path, 'PNG')
print(f"Created launch screen at {output_path}")

# Also create smaller versions
for size_name, (w, h) in [
    ("launch-screen@2x.png", (750, 1334)),
    ("launch-screen@3x.png", (1125, 2436)),
]:
    resized = img.resize((w, h), Image.Resampling.LANCZOS)
    resized.save(f"{output_dir}/{size_name}", 'PNG')
    print(f"Created {size_name}")
EOF

# Create Contents.json for launch screen
cat > "$LAUNCH_DIR/Contents.json" << 'EOF'
{
  "images" : [
    {
      "filename" : "launch-screen.png",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "launch-screen@2x.png",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "launch-screen@3x.png",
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

# Update the LaunchScreen configuration
echo -e "${YELLOW}Configuring launch screen in app...${NC}"

# Create a LaunchScreen view
cat > "/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/LaunchScreen.swift" << 'EOF'
import SwiftUI

struct LaunchScreen: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.647, blue: 0), Color(red: 1.0, green: 0.42, blue: 0.208)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.white)
                
                Text("ForkCast")
                    .font(.system(size: 50, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Stop arguing about dinner")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
    }
}

#Preview {
    LaunchScreen()
}
EOF

echo "================================"
echo -e "${GREEN}✅ All assets generated successfully!${NC}"
echo -e "${YELLOW}Rebuild the app in Xcode to see the new icon and launch screen${NC}"