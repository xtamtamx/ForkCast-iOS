#!/bin/bash

# Generate app icon and launch screen from SVG
set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}🎨 Generating ForkCast App Assets from SVG${NC}"
echo "================================"

# Paths
LOGO_SVG="/Volumes/Satechi/Code/forkcast/Forkcast-logo.svg"
ASSETS_DIR="/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/Assets.xcassets"
ICON_DIR="$ASSETS_DIR/AppIcon.appiconset"
LAUNCH_DIR="$ASSETS_DIR/LaunchScreen.imageset"

# Create directories
mkdir -p "$ICON_DIR"
mkdir -p "$LAUNCH_DIR"

# Generate App Icon from SVG
echo -e "${YELLOW}Converting SVG to 1024x1024 app icon...${NC}"

# Convert SVG to PNG with white background (iOS requires opaque icons)
rsvg-convert -w 1024 -h 1024 \
    --background-color=white \
    "$LOGO_SVG" \
    -o "$ICON_DIR/icon-1024.png"

echo -e "${GREEN}✅ App icon generated from SVG${NC}"

# Generate Launch Screen
echo -e "${YELLOW}Creating launch screen with SVG logo...${NC}"

# First convert the SVG logo to a transparent PNG
rsvg-convert -w 400 -h 400 \
    "$LOGO_SVG" \
    -o "/tmp/forkcast-logo-temp.png"

# Create launch screen with gradient background and logo using Python
python3 << 'EOF'
from PIL import Image, ImageDraw, ImageFont
import os

# Standard iPhone sizes
sizes = [
    ("launch-screen.png", 1170, 2532),  # iPhone 14 Pro
    ("launch-screen@2x.png", 750, 1334),  # iPhone SE
    ("launch-screen@3x.png", 1125, 2436),  # iPhone X/11 Pro
]

output_dir = "/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/Assets.xcassets/LaunchScreen.imageset"
os.makedirs(output_dir, exist_ok=True)

# Load the logo
logo = Image.open("/tmp/forkcast-logo-temp.png")

for filename, width, height in sizes:
    # Create gradient background
    img = Image.new('RGBA', (width, height), (255, 165, 0, 255))
    draw = ImageDraw.Draw(img)
    
    # Create gradient effect from #FFA500 to #FF6B35
    for i in range(height):
        ratio = i / height
        r = int(255 * (1 - ratio * 0.1))
        g = int(165 - (165 - 107) * ratio)
        b = int(0 + 53 * ratio)
        draw.rectangle([0, i, width, i+1], fill=(r, g, b))
    
    # Resize logo proportionally to fit
    logo_size = min(width // 3, height // 5)
    logo_resized = logo.resize((logo_size, logo_size), Image.Resampling.LANCZOS)
    
    # Calculate position to center the logo
    logo_x = (width - logo_size) // 2
    logo_y = (height - logo_size) // 2 - 100
    
    # Paste logo with transparency
    img.paste(logo_resized, (logo_x, logo_y), logo_resized if logo_resized.mode == 'RGBA' else None)
    
    # Add tagline text
    try:
        font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", int(height * 0.02))
    except:
        font = ImageFont.load_default()
    
    tagline = "Stop arguing about dinner"
    bbox = draw.textbbox((0, 0), tagline, font=font)
    text_width = bbox[2] - bbox[0]
    text_x = (width - text_width) // 2
    text_y = logo_y + logo_size + 60
    
    draw.text((text_x, text_y), tagline, fill='white', font=font)
    
    # Save
    output_path = f"{output_dir}/{filename}"
    img.save(output_path, 'PNG')
    print(f"Created {filename}")

# Clean up temp file
os.remove("/tmp/forkcast-logo-temp.png")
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

echo -e "${GREEN}✅ Launch screen created with SVG logo${NC}"

# Create LaunchScreen SwiftUI view
cat > "/Volumes/Satechi/Code/forkcast/ForkCast-iOS/ForkCast/LaunchScreen.swift" << 'EOF'
import SwiftUI

struct LaunchScreen: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Gradient background matching our theme
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.647, blue: 0),     // #FFA500
                    Color(red: 1.0, green: 0.42, blue: 0.208)   // #FF6B35
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Use the actual launch screen image we created
                Image("LaunchScreen")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                    .scaleEffect(isAnimating ? 1.0 : 0.8)
                    .opacity(isAnimating ? 1.0 : 0.0)
                
                Text("Stop arguing about dinner")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
                    .opacity(isAnimating ? 1.0 : 0.0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                isAnimating = true
            }
        }
    }
}

#Preview {
    LaunchScreen()
}
EOF

echo "================================"
echo -e "${GREEN}✅ All assets generated from SVG successfully!${NC}"
echo -e "${YELLOW}Rebuild the app in Xcode to see the new icon and launch screen${NC}"