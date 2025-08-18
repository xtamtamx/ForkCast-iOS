# ForkCast iOS Deployment Guide

## Prerequisites

1. **Apple Developer Account**
   - Required for device testing and App Store submission
   - Sign up at https://developer.apple.com

2. **Xcode Setup**
   - Install Xcode from Mac App Store
   - Sign in with your Apple ID: Xcode > Settings > Accounts

3. **Configure Supabase**
   - Get your Supabase project URL and anon key
   - Update `Configuration.swift` with your credentials

## Quick Start - Run on Your iPhone

### Step 1: Open the Project
```bash
cd /Volumes/Satechi/Code/forkcast/ForkCast-iOS
open ForkCast.xcodeproj
```

### Step 2: Configure Signing
1. Select the ForkCast project in Xcode
2. Go to "Signing & Capabilities" tab
3. Check "Automatically manage signing"
4. Select your team (Personal Team is fine for testing)

### Step 3: Connect Your iPhone
1. Connect iPhone via USB cable
2. Trust the computer on your iPhone when prompted
3. Select your device from the device menu (top toolbar)

### Step 4: Build and Run
1. Press `Cmd+R` or click the Play button
2. Wait for the build to complete
3. On first run, you'll see an "Untrusted Developer" error

### Step 5: Trust Developer Certificate
On your iPhone:
1. Go to Settings > General > VPN & Device Management
2. Under "Developer App" section, tap your developer account
3. Tap "Trust [Your Name]"
4. Tap "Trust" in the popup

### Step 6: Launch the App
The app should now launch on your iPhone!

## Using the Build Script

### Build for Simulator
```bash
./build.sh simulator
```

### Build for Device
```bash
./build.sh device
```

### Create Archive for App Store
```bash
./build.sh archive
```

## Configuration

### Update API Keys
Edit `Configuration.swift`:
```swift
static let supabaseURL = "https://your-project.supabase.co"
static let supabaseAnonKey = "your-anon-key"
static let groqAPIKey = "your-groq-api-key"
```

### Bundle Identifier
If you want to change the bundle ID:
1. Select project in Xcode
2. Change "Bundle Identifier" to your domain (e.g., com.yourname.forkcast)

## Testing Features

### Test Accounts
Create test accounts in Supabase Dashboard for testing partner features.

### Test Notifications
1. Run on a physical device (notifications don't work on simulator)
2. Accept notification permissions when prompted
3. Schedule test notifications from Settings

### Test In-App Purchases
1. Create sandbox tester account in App Store Connect
2. Sign out of App Store on device
3. Make purchase in app
4. Sign in with sandbox account when prompted

## Troubleshooting

### "Unable to install" Error
- Check that your device has enough storage
- Restart your iPhone
- Clean build folder: `Cmd+Shift+K`
- Delete app from device and try again

### "Untrusted Developer" Error
- Follow Step 5 above to trust your developer certificate
- Make sure you're using the same Apple ID in Xcode and on device

### Build Fails
- Update Xcode to latest version
- Reset package caches: File > Packages > Reset Package Caches
- Clean derived data: `rm -rf ~/Library/Developer/Xcode/DerivedData`

### App Crashes on Launch
- Check Configuration.swift has valid API keys
- Verify Supabase project is active
- Check device logs in Xcode: Window > Devices and Simulators

## App Store Submission

### 1. Prepare for Release
- Update version number and build number
- Add app screenshots for all device sizes
- Write app description and release notes
- Set up App Store Connect listing

### 2. Create Archive
```bash
./build.sh archive
```
Or in Xcode:
1. Select "Any iOS Device" as destination
2. Product > Archive

### 3. Upload to App Store Connect
1. Window > Organizer
2. Select your archive
3. Click "Distribute App"
4. Choose "App Store Connect"
5. Follow the upload wizard

### 4. Submit for Review
1. Log in to App Store Connect
2. Complete all required information
3. Submit for review

## Required App Store Assets

### App Icons
- 1024x1024px for App Store
- Place in `Assets.xcassets/AppIcon.appiconset/`

### Screenshots
Required sizes:
- 6.7" (iPhone 14 Pro Max): 1290 × 2796
- 6.5" (iPhone 11 Pro Max): 1242 × 2688
- 5.5" (iPhone 8 Plus): 1242 × 2208
- 12.9" (iPad Pro): 2048 × 2732

### App Preview (Optional)
- 15-30 second video
- Same sizes as screenshots

## Contact

For deployment support: support@forkcast.app