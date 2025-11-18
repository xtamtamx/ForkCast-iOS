# 🍴 ForkCast

**Stop arguing about dinner. Start agreeing on meals.**

ForkCast is an AI-powered meal planning app for groups. Create a group with your partner, family, or roommates, set dietary preferences, and let AI suggest personalized meals that everyone will love. Vote on meals together with a fun Tinder-style interface and build your weekly meal plan collaboratively.

## ✨ Features

### Current Implementation

- ✅ **Complete Onboarding Flow** - Profile creation, dietary restrictions, group setup
- ✅ **AI Meal Generation** - Powered by Groq AI with smart fallback suggestions
- ✅ **Group Voting** - Tinder-style swipe interface for collaborative meal selection
- ✅ **Weekly Planner** - Visual calendar showing your meal schedule
- ✅ **Shopping List** - Checklist for meal ingredients with progress tracking
- ✅ **Dietary Awareness** - Respects vegan, vegetarian, gluten-free, allergies, and more
- ✅ **Native iOS** - Built with SwiftUI for iOS 17+

### Coming Soon

- 🔄 Data persistence (Core Data or cloud storage)
- 🔄 Shopping list generation from meal ingredients
- 🔄 Share meal plans and shopping lists
- 🔄 Recipe details and cooking instructions
- 🔄 Partner synchronization via backend

## 🚀 Quick Start

### Prerequisites

- macOS with Xcode 15.0+
- iOS 17.0+ device or simulator
- Groq API key (free at [console.groq.com](https://console.groq.com))

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/xtamtamx/ForkCast-iOS.git
   cd ForkCast-iOS
   ```

2. **Open in Xcode**
   ```bash
   open ForkCast.xcodeproj
   ```

3. **Configure environment variables** (See [SETUP.md](SETUP.md) for detailed instructions)
   - Product > Scheme > Edit Scheme... (or `Cmd+Shift+,`)
   - Add environment variables under Run > Arguments > Environment Variables:
     - `GROQ_API_KEY` - Your Groq API key (required for AI features)
     - `SUPABASE_URL` - (Optional) Your Supabase project URL
     - `SUPABASE_ANON_KEY` - (Optional) Your Supabase anon key

4. **Run the app**
   - Select a simulator or connected device
   - Press `Cmd+R`

For complete setup instructions, see **[SETUP.md](SETUP.md)**.

## 📖 Documentation

- **[SETUP.md](SETUP.md)** - Detailed setup and configuration guide
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - App Store deployment instructions

## 🏗️ Architecture

The app uses a monolithic architecture with all views, models, and logic consolidated into three main files:

```
ForkCast/
├── ForkCastApp.swift      # App entry point + all views (2768 lines)
├── Models.swift           # Data models, enums, validation
├── GroqService.swift      # AI meal generation service
├── Configuration.swift    # Environment variable management
└── Assets.xcassets/       # App icons and images
```

## 🔑 API Keys

### Groq AI (Required for AI Features)

1. Create a free account at [console.groq.com](https://console.groq.com)
2. Generate an API key
3. Add to Xcode scheme as `GROQ_API_KEY`

**Note:** The app works without a Groq key, but will use fallback meal suggestions instead of AI-generated ones.

### Supabase (Optional)

Currently used for authentication and group synchronization. The app functions without Supabase in local-only mode.

## 🧪 Testing

```bash
# Run tests in Xcode
Cmd+U

# Or from command line
xcodebuild test -scheme ForkCast \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

**Note:** Test coverage is currently minimal and being expanded.

## 🛠️ Development

### Project Status

This is an active development project. The core functionality is complete and working:
- Onboarding flow ✅
- AI meal generation ✅
- Group voting interface ✅
- Weekly schedule view ✅
- Shopping list UI ✅

**Known Limitations:**
- No data persistence between app launches
- Shopping list uses placeholder items (not generated from selected meals)
- Share functionality is UI-only
- Backend synchronization requires Supabase setup

### Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📱 Screenshots

*(Screenshots coming soon)*

## 🐛 Troubleshooting

### "Missing API key" warning
The app will run without API keys, using fallback meal suggestions. Add a Groq API key for AI-powered meal generation.

### Build errors
```bash
# Clean build folder
Cmd+Shift+K

# Reset package caches
File > Packages > Reset Package Caches
```

### Simulator crashes
- Reset simulator: Device > Erase All Content and Settings
- Try iPhone 15 Pro simulator (recommended)

For more help, see [SETUP.md](SETUP.md) or open an issue.

## 📄 License

Copyright © 2024 ForkCast. All rights reserved.

## 📧 Support

- **Issues**: [GitHub Issues](https://github.com/xtamtamx/ForkCast-iOS/issues)
- **Email**: support@forkcast.app

---

**Made with ❤️ for people who are tired of the "What's for dinner?" argument**