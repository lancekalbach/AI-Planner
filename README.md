# AI Meal Planner iOS App

An iOS app that helps you plan meals with AI assistance and navigate through grocery stores efficiently.

## Features

- 🤖 **AI-Powered Meal Planning**: Generate personalized meal plans based on your preferences, dietary restrictions, and goals
- 🛒 **Grocery Store Navigation**: Find your way through the grocery store with optimized shopping routes
- 📋 **Smart Shopping Lists**: Automatically organized by store sections
- 🍽️ **Recipe Management**: Save and manage your favorite recipes
- 📊 **Nutrition Tracking**: Track calories and macronutrients

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

## Setup

1. **Open the Project**
   - Open `AIMealPlanner.xcodeproj` in Xcode 14.0 or later
   - Make sure you have iOS 15.0+ SDK installed

2. **Configure API Key**
   - Open the app and go to Settings tab
   - Enter your OpenAI API key (or set it in `Config.swift` if preferred)
   - You can get an API key from [OpenAI's website](https://platform.openai.com/api-keys)

3. **Configure Signing**
   - Select the project in Xcode
   - Go to "Signing & Capabilities"
   - Select your development team
   - Xcode will automatically manage provisioning

4. **Build and Run**
   - Select a simulator or connected device
   - Press Cmd+R to build and run

## Features in Detail

### AI Meal Planning
- Generate personalized meal plans for 1-14 days
- Customize based on dietary restrictions (vegetarian, vegan, gluten-free, etc.)
- Set calorie goals and serving sizes
- Choose cuisine preferences
- Adjust for cooking skill level

### Grocery Store Navigation
- Automatically organize shopping list by store sections
- Optimized route through the grocery store
- Real-time location tracking (requires location permissions)
- Step-by-step navigation with progress tracking
- Check off items as you shop

### Smart Shopping Lists
- Ingredients automatically consolidated from all meals
- Organized by grocery category (Produce, Meat, Dairy, etc.)
- Share your shopping list
- Track what you've already picked up

## Project Structure

```
AIMealPlanner/
├── Models/          # Data models
├── Views/           # SwiftUI views
├── Services/        # Business logic and API services
├── Utilities/       # Helper functions and extensions
└── Resources/       # Assets and configuration
```

## API Configuration

This app uses OpenAI's API for meal planning. You'll need to:
1. Get an API key from OpenAI
2. Add it to `Config.swift` or use environment variables

## License

MIT License

