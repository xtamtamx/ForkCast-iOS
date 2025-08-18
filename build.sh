#!/bin/bash

# ForkCast iOS Build Script
# This script builds the iOS app for device or simulator

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🍴 ForkCast iOS Build Script${NC}"
echo "================================"

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo -e "${RED}Error: Xcode is not installed${NC}"
    exit 1
fi

# Parse arguments
BUILD_TYPE=${1:-simulator}
CONFIGURATION=${2:-Debug}

# Set project path
PROJECT_PATH="ForkCast.xcodeproj"
SCHEME="ForkCast"

# Clean build folder
echo -e "${YELLOW}Cleaning build folder...${NC}"
xcodebuild clean -project "$PROJECT_PATH" -scheme "$SCHEME" -configuration "$CONFIGURATION" -quiet

# Build based on type
if [ "$BUILD_TYPE" = "simulator" ]; then
    echo -e "${YELLOW}Building for iOS Simulator...${NC}"
    
    # Build for simulator
    xcodebuild build \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME" \
        -configuration "$CONFIGURATION" \
        -sdk iphonesimulator \
        -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
        -quiet \
        -derivedDataPath ./build
    
    echo -e "${GREEN}✅ Build successful for iOS Simulator${NC}"
    
    # Launch in simulator
    echo -e "${YELLOW}Launching app in simulator...${NC}"
    xcrun simctl boot "iPhone 15 Pro" 2>/dev/null || true
    xcrun simctl install "iPhone 15 Pro" "./build/Build/Products/$CONFIGURATION-iphonesimulator/ForkCast.app"
    xcrun simctl launch "iPhone 15 Pro" "com.forkcast.app"
    
    echo -e "${GREEN}✅ App launched in simulator${NC}"
    
elif [ "$BUILD_TYPE" = "device" ]; then
    echo -e "${YELLOW}Building for iOS Device...${NC}"
    
    # Build for device
    xcodebuild build \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME" \
        -configuration "$CONFIGURATION" \
        -sdk iphoneos \
        -quiet \
        -derivedDataPath ./build
    
    echo -e "${GREEN}✅ Build successful for iOS Device${NC}"
    echo -e "${YELLOW}Connect your device and run from Xcode to install${NC}"
    
elif [ "$BUILD_TYPE" = "archive" ]; then
    echo -e "${YELLOW}Creating archive for App Store...${NC}"
    
    # Archive for App Store
    xcodebuild archive \
        -project "$PROJECT_PATH" \
        -scheme "$SCHEME" \
        -configuration "Release" \
        -sdk iphoneos \
        -archivePath ./build/ForkCast.xcarchive \
        -quiet
    
    echo -e "${GREEN}✅ Archive created successfully${NC}"
    echo -e "${YELLOW}Archive location: ./build/ForkCast.xcarchive${NC}"
    echo -e "${YELLOW}Open with: open ./build/ForkCast.xcarchive${NC}"
    
else
    echo -e "${RED}Invalid build type. Use: simulator, device, or archive${NC}"
    exit 1
fi

echo "================================"
echo -e "${GREEN}Build completed!${NC}"