# ForkCast iOS Setup Guide

## Overview

ForkCast is a native iOS app for group meal planning with AI-powered suggestions. This guide will help you get the app running on your development machine.

## Prerequisites

- **macOS** with Xcode 15.0 or later
- **iOS 17.0+** device or simulator
- **Apple Developer Account** (for device testing)
- **Groq API Key** (free at [console.groq.com](https://console.groq.com))
- **Supabase Project** (optional - for backend features)

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/xtamtamx/ForkCast-iOS.git
cd ForkCast-iOS
```

### 2. Configure Environment Variables

The app requires environment variables for API access. There are two ways to configure them:

#### Option A: Using Xcode Scheme (Recommended)

1. Open `ForkCast.xcodeproj` in Xcode
2. Select **Product > Scheme > Edit Scheme...** (or press `Cmd+Shift+,`)
3. Select **Run** in the left sidebar
4. Go to the **Arguments** tab
5. Under **Environment Variables**, click the **+** button and add:

   | Name | Value |
   |------|-------|
   | `GROQ_API_KEY` | Your Groq API key from console.groq.com |
   | `SUPABASE_URL` | (Optional) Your Supabase project URL |
   | `SUPABASE_ANON_KEY` | (Optional) Your Supabase anon key |

6. Click **Close**

#### Option B: Using .env File (Alternative)

**Note:** This method requires additional setup and is not natively supported by Xcode.

1. Copy the example file:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` and add your actual API keys:
   ```bash
   GROQ_API_KEY=gsk_your_actual_groq_api_key_here
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your_supabase_anon_key_here
   ```

3. Use a tool like [Mint](https://github.com/yonaskolb/Mint) with the `envup` package to load environment variables at build time.

### 3. Get a Groq API Key (Required for AI Features)

1. Go to [console.groq.com](https://console.groq.com)
2. Sign up or log in
3. Navigate to **API Keys**
4. Click **Create API Key**
5. Copy the key (it starts with `gsk_`)
6. Add it to your Xcode scheme as shown above

**Note:** The app will work without a Groq API key, but will use fallback meal suggestions instead of AI-generated ones.

### 4. Supabase Setup (Optional)

Supabase is used for:
- User authentication
- Group meal planning
- Vote synchronization

If you want to skip Supabase:
- The app will run in local mode
- No authentication required
- Data is not persisted between app launches

To set up Supabase:

1. Create a free account at [supabase.com](https://supabase.com)
2. Create a new project
3. Go to **Settings > API**
4. Copy the **Project URL** and **anon public** key
5. Add them to your Xcode scheme environment variables

## Building and Running

### Run on Simulator

1. Open `ForkCast.xcodeproj` in Xcode
2. Select a simulator from the device menu (e.g., **iPhone 15 Pro**)
3. Press `Cmd+R` or click the ▶️ button
4. The app will build and launch

### Run on Physical Device

1. Connect your iPhone via USB
2. Select your device from the device menu
3. In Xcode, select the **ForkCast** target
4. Go to **Signing & Capabilities**
5. Select your **Team** from the dropdown
6. Xcode will automatically manage provisioning
7. Press `Cmd+R` to build and run

**First-time device setup:**
- On your iPhone, go to **Settings > General > VPN & Device Management**
- Tap on your developer certificate
- Tap **Trust [Your Name]**

## App Features

### Current Implementation

The app includes:

✅ **Complete Onboarding Flow**
- User profile creation
- Dietary restrictions and preferences
- Group setup with multiple members
- Meal type and day selection
- Mood tag selection

✅ **AI Meal Generation**
- Groq AI integration with fallback support
- Respects all dietary restrictions
- Adapts to group preferences
- Generates diverse meal suggestions

✅ **Voting System**
- Tinder-style swipe interface
- Group voting with approval tracking
- Automatic meal regeneration on rejection

✅ **Weekly Schedule**
- Visual calendar view
- Meal planning by day and meal type
- Edit and rearrange meals

✅ **Shopping List**
- Ingredient checklist
- Progress tracking
- Share functionality (UI implemented)

### Limitations

⚠️ **Current Limitations:**
- No data persistence (meals/votes lost on app restart)
- Shopping list uses placeholder items (not generated from meal plan)
- No backend synchronization (requires Supabase setup)
- Share functionality is UI-only (not wired up)

These are planned for future updates.

## Project Structure

```
ForkCast-iOS/
├── ForkCast/                    # Main app bundle
│   ├── ForkCastApp.swift       # App entry point + all views (monolithic)
│   ├── Models.swift            # Data models and enums
│   ├── GroqService.swift       # AI meal generation service
│   ├── Configuration.swift     # Environment variable handling
│   ├── Assets.xcassets/        # Images and colors
│   └── Info.plist             # App configuration
├── ForkCast.xcodeproj/         # Xcode project
├── Package.swift               # Swift Package Manager config
├── README.md                   # Project overview
├── SETUP.md                    # This file
├── DEPLOYMENT.md               # App Store deployment guide
└── .env.example                # Environment variable template
```

## Troubleshooting

### Build Errors

**"Missing API key"**
- Check that environment variables are set in the Xcode scheme
- The app will run without keys, but use fallback data

**"No such module 'Supabase'"**
```bash
# Reset package caches
File > Packages > Reset Package Caches
# Clean build folder
Cmd+Shift+K
```

**"Signing for requires a development team"**
- Go to **Signing & Capabilities**
- Select your **Team** from the dropdown
- If you don't have a team, create a free Apple ID and add it in Xcode > Preferences > Accounts

### Simulator Issues

**App crashes on launch**
- Check Console for error messages
- Reset simulator: **Device > Erase All Content and Settings**
- Try a different simulator (iPhone 15 Pro recommended)

**UI looks wrong**
- The app is designed for iOS 17+
- Some features may not work on older simulators

### Runtime Errors

**"Failed to generate meals"**
- Check internet connection
- Verify Groq API key is correct
- The app will fallback to local suggestions if API fails

**"Configuration validation failed"**
- This is just a warning if API keys are missing
- The app will still function with fallback data

## Running Tests

```bash
# Run all tests
Cmd+U

# Or from command line
xcodebuild test -scheme ForkCast -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

**Note:** Test suite is currently minimal and will be expanded.

## Development Workflow

### Making Changes

1. Create a feature branch:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Make your changes in Xcode

3. Test thoroughly on simulator and device

4. Commit with descriptive messages:
   ```bash
   git add .
   git commit -m "feat: add meal regeneration button"
   ```

5. Push to your fork and create a pull request

### Code Style

- Follow Swift API Design Guidelines
- Use meaningful variable names
- Add comments for complex logic
- Keep functions focused and small

## Next Steps

After getting the app running:

1. **Test the onboarding flow** - Create a profile and group
2. **Try meal generation** - Both with and without Groq API key
3. **Test voting** - Swipe through meals and approve/reject
4. **Check the schedule** - View your meal plan for the week
5. **Explore the shopping list** - See the checklist functionality

## Support

- **Issues**: [GitHub Issues](https://github.com/xtamtamx/ForkCast-iOS/issues)
- **Email**: support@forkcast.app
- **Documentation**: See README.md and DEPLOYMENT.md

## License

Copyright © 2024 ForkCast. All rights reserved.
