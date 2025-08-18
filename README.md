# ForkCast iOS App

Stop arguing about dinner. Start agreeing on meals.

## Setup Instructions

### Prerequisites
- Xcode 15.0 or later
- iOS 17.0+ device or simulator
- Apple Developer Account (for device testing)

### Configuration

1. **Clone the repository**
   ```bash
   cd /Volumes/Satechi/Code/forkcast/ForkCast-iOS
   ```

2. **Open in Xcode**
   ```bash
   open ForkCast.xcodeproj
   ```
   Or double-click the `ForkCast.xcodeproj` file

3. **Configure Supabase**
   - Edit `Configuration.swift`
   - Add your Supabase URL and anon key:
   ```swift
   static let supabaseURL = "https://your-project.supabase.co"
   static let supabaseAnonKey = "your-anon-key"
   ```

4. **Configure Signing**
   - Select the ForkCast project in Xcode
   - Go to "Signing & Capabilities" tab
   - Select your team in "Team" dropdown
   - Xcode will automatically manage provisioning profiles

### Building and Running

#### On Simulator
1. Select an iPhone simulator from the device menu (e.g., iPhone 15 Pro)
2. Press `Cmd+R` or click the Play button
3. The app will build and launch in the simulator

#### On Physical Device
1. Connect your iPhone via USB
2. Select your device from the device menu
3. Trust the computer on your iPhone if prompted
4. Press `Cmd+R` or click the Play button
5. On first run, go to Settings > General > Device Management on your iPhone
6. Trust the developer certificate

### Features

- **Swipe Interface**: Tinder-style meal selection
- **Partner Sync**: Connect with your partner to vote on meals together
- **Meal Planning**: Plan your weekly meals
- **Shopping List**: Auto-generated shopping lists from meal plans
- **Dietary Preferences**: Set your dietary restrictions and preferences
- **Native iOS Design**: Built with SwiftUI for a native iOS experience

### Project Structure

```
ForkCast-iOS/
├── ForkCastApp.swift          # Main app entry point
├── Models/                    # Data models
│   └── Meal.swift            # Meal and related models
├── Views/                     # SwiftUI views
│   ├── Auth/                 # Authentication views
│   ├── ContentView.swift     # Main content view
│   ├── HomeView.swift        # Home dashboard
│   ├── MealSwipeView.swift   # Swipe interface
│   ├── ShoppingListView.swift # Shopping list
│   ├── PartnerView.swift     # Partner management
│   └── SettingsView.swift    # Settings
├── Managers/                  # Business logic
│   ├── AuthManager.swift     # Authentication
│   └── MealManager.swift     # Meal data management
└── Info.plist                # App configuration
```

### Troubleshooting

#### Build Errors
- Clean build folder: `Cmd+Shift+K`
- Reset package caches: File > Packages > Reset Package Caches
- Delete derived data: ~/Library/Developer/Xcode/DerivedData

#### Simulator Issues
- Reset simulator: Device > Erase All Content and Settings
- Try a different simulator device

#### Device Trust Issues
- Go to Settings > General > Device Management
- Select your developer account
- Tap "Trust [Developer Name]"

### Testing

Run tests with `Cmd+U` or Product > Test

### Deployment

1. **Archive the app**
   - Select "Any iOS Device" as the destination
   - Product > Archive
   
2. **Upload to App Store Connect**
   - Window > Organizer
   - Select your archive
   - Click "Distribute App"
   - Follow the upload wizard

### Support

For issues or questions, contact support@forkcast.app

## License

Copyright © 2024 ForkCast. All rights reserved.