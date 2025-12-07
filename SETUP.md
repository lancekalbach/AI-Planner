# Setup Guide

## Prerequisites

- macOS with Xcode 14.0 or later
- iOS 15.0+ device or simulator
- OpenAI API key (get one at https://platform.openai.com/api-keys)

## Step-by-Step Setup

### 1. Clone or Download the Project

If you have the project files, navigate to the project directory:
```bash
cd ai_planner
```

### 2. Open in Xcode

```bash
open AIMealPlanner.xcodeproj
```

Or double-click `AIMealPlanner.xcodeproj` in Finder.

### 3. Configure Code Signing

1. In Xcode, select the project in the navigator
2. Select the "AIMealPlanner" target
3. Go to "Signing & Capabilities" tab
4. Check "Automatically manage signing"
5. Select your Apple Developer Team

### 4. Set Up API Key

**Option A: Through the App (Recommended)**
1. Build and run the app
2. Go to the Settings tab
3. Tap "Set API Key"
4. Enter your OpenAI API key

**Option B: In Code**
1. Open `AIMealPlanner/Config.swift`
2. Set `defaultAPIKey` to your API key (not recommended for production)

### 5. Configure Location Services

The app needs location permissions for grocery store navigation:
1. The app will request permission when you first use navigation
2. Or go to Settings > Privacy > Location Services > AI Meal Planner
3. Select "While Using the App"

### 6. Build and Run

1. Select a simulator or connected device from the device menu
2. Press `Cmd+R` or click the Play button
3. The app should launch on your device/simulator

## Troubleshooting

### Build Errors

**"No such module 'SwiftUI'"**
- Make sure you're using Xcode 14.0+ with iOS 15.0+ SDK

**Code Signing Errors**
- Make sure you've selected a development team in Signing & Capabilities
- For simulator, you can use "Personal Team" (free)

**API Key Not Working**
- Verify your API key is correct
- Check your OpenAI account has credits
- Make sure you're using a valid API key format (starts with `sk-`)

### Runtime Issues

**Location Services Not Working**
- Make sure you've granted location permissions
- For simulator, go to Features > Location > Custom Location to set a test location

**Meal Plan Generation Fails**
- Check your internet connection
- Verify your API key is valid and has credits
- Check the error message in the app for details

## Next Steps

1. **Generate Your First Meal Plan**
   - Go to Meal Planner tab
   - Tap "Generate Meal Plan"
   - Select number of days
   - Tap "Generate Meal Plan"

2. **Customize Preferences**
   - Go to Meal Planner tab
   - Tap the settings icon
   - Configure your dietary restrictions and preferences

3. **Use Grocery Navigation**
   - Generate a meal plan first
   - Go to Grocery List tab to see your shopping list
   - Go to Navigate tab to start store navigation

## Development Notes

- The app uses UserDefaults for local storage
- Meal plans are saved automatically
- API keys are stored securely using @AppStorage
- Location data is only used when actively navigating

