# The Rock Radio App

A mobile and desktop application for "The Rock" radio station built with Flutter.

## Features

- Live streaming of radio content
- Modern dark UI with rock-themed styling
- Playback controls (play/pause)
- Now playing information display
- Cross-platform support (iOS, Android, Windows, macOS, Linux)

## Project Structure

```
lib/
├── main.dart              # Application entry point
├── screens/
│   └── home_page.dart     # Main home screen UI
├── services/
│   └── audio_service.dart # Audio streaming service
└── providers/
    └── providers.dart     # State management setup
```

## Getting Started

### Prerequisites

- Flutter SDK (latest version)
- Dart SDK (latest version)
- Android Studio / Xcode (for mobile deployment)

### Installation

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the application

## Development

### Adding a New Feature

1. Create any necessary service classes in the `services/` directory
2. Add providers if needed in the `providers/` directory
3. Create UI components in the `screens/` or `widgets/` directory
4. Update the main app or navigation as needed

### Customizing the Theme

The app theme is defined in `main.dart` in the `ThemeData` object. Modify the colors and styles there to change the app's appearance.

## Deployment

### Android

```
flutter build apk --release
```

### iOS

```
flutter build ios --release
```

### Web

```
flutter build web --release
```

### Desktop

```
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

## License

This project is proprietary and confidential.

## Contact

For any inquiries, please contact the development team.