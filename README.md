# TaskFlow - Flutter iOS Task Management App

A beautiful, fully-functional task management app built with Flutter and Dart.

## Features

- ✅ **Task Management** - Create, edit, delete, and complete tasks
- 🏷️ **Categories** - Organize tasks with color-coded categories
- 🎯 **Priorities** - High, Medium, Low priority levels with visual indicators
- 📅 **Due Dates** - Set deadlines with overdue warnings
- 💾 **Local Storage** - Persistent data with Hive database
- 🌙 **Dark Mode** - Automatic system theme detection
- 🔍 **Search & Filter** - Find tasks quickly
- 👆 **Swipe Actions** - iOS-style gestures for quick actions

## Screenshots

The app features a modern, premium iOS-style design with:
- Animated splash screen with gradient logo
- Clean home screen with stats cards
- Category filter chips
- Beautiful task cards with priority badges
- Smooth animations and haptic feedback

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0.0 or higher)
- For iOS builds: Mac with Xcode installed
- For Android builds: Android Studio with SDK

### Installation

1. **Install Flutter** (if not already installed):
   ```bash
   # Download Flutter SDK from https://docs.flutter.dev/get-started/install
   # Add Flutter to your PATH
   ```

2. **Navigate to project directory**:
   ```bash
   cd taskapp
   ```

3. **Get dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the app**:
   ```bash
   # For iOS (requires Mac with Xcode)
   flutter run -d ios

   # For Android
   flutter run -d android

   # For Web (works on Windows)
   flutter run -d chrome
   ```

## Project Structure

```
lib/
├── main.dart                 # App entry point with splash screen
├── models/
│   ├── task.dart            # Task model with Hive persistence
│   ├── category.dart        # Category model
│   └── priority.dart        # Priority enum
├── services/
│   └── database_service.dart # Hive initialization
├── repositories/
│   ├── task_repository.dart  # Task CRUD operations
│   └── category_repository.dart
├── providers/
│   ├── task_provider.dart    # Riverpod state management
│   ├── category_provider.dart
│   └── filter_provider.dart
├── theme/
│   ├── app_theme.dart        # Material theme configuration
│   └── app_colors.dart       # Color palette
├── widgets/
│   ├── task_card.dart        # Task list item with swipe actions
│   ├── category_chip.dart    # Category badge
│   ├── priority_badge.dart   # Priority indicator
│   ├── empty_state.dart      # Empty list placeholder
│   ├── search_bar.dart       # Search input
│   └── custom_bottom_sheet.dart
└── screens/
    ├── home_screen.dart      # Main task list
    ├── add_task_screen.dart  # Create/edit task form
    ├── task_detail_screen.dart
    ├── categories_screen.dart
    └── settings_screen.dart
```

## Dependencies

- `flutter_riverpod` - State management
- `hive_flutter` - Local database
- `uuid` - Unique ID generation
- `intl` - Date formatting
- `flutter_slidable` - Swipe actions
- `animations` - Smooth transitions
- `google_fonts` - Typography

## Building for iOS

Since you're on Windows, you'll need to use one of these options to build for iOS:

### Option 1: Use a Mac
Transfer the project to a Mac and run:
```bash
flutter build ios --release
```

### Option 2: Use Codemagic (Cloud CI/CD)
1. Push your code to GitHub
2. Sign up at [codemagic.io](https://codemagic.io)
3. Connect your repository
4. Build and get your iOS app

### Option 3: Use GitHub Actions
Create a workflow that builds on macOS runners.

## License

MIT License - feel free to use this project for learning or personal use.

---

Built with ❤️ using Flutter
