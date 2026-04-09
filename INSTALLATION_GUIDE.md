## Prerequisites

- **Flutter SDK**: Version 3.8.1 or higher
- **Dart**: Version 3.8.1 or higher (included with Flutter)
- **IDE**: Android Studio, VS Code, or Xcode
- **Platform Requirements**:
  - **Android**: SDK 21+ (for deployment)
  - **iOS**: iOS 12+ (requires macOS with Xcode)
  - **Windows/macOS/Linux**: Desktop development packages

## Installation

### 1. Clone the Repository

```bash
git clone https://github.com/braeson-nyahera/farm_mate.git
cd farm_mate
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Environment Setup

Create a `.env` file in the project root directory with your Firebase configuration:

```bash
cp .env.example .env
```

Edit `.env` with your Firebase credentials:

### 4. Firebase Setup

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Add both Android and iOS apps to your Firebase project
3. Download the configuration files:
   - **Android**: `google-services.json` (place in `android/app/`)
   - **iOS**: `GoogleService-Info.plist` (Xcode will handle this)
4. Copy your Firebase credentials to the `.env` file

### 5. Generate Dart Firebase Options

```bash
flutterfire configure
```

This will automatically generate `lib/firebase_options.dart` with your Firebase configuration.

## Building & Running

### Development Mode (Hot Reload)

```bash
flutter run
```

### Android Build

**Debug APK:**
```bash
flutter build apk --debug
```

**Release APK:**
```bash
flutter build apk --release
```

### iOS Build

```bash
flutter build ios
```

### Web Build

```bash
flutter build web
```

### Desktop Builds

**Windows:**
```bash
flutter build windows
```

**macOS:**
```bash
flutter build macos
```

**Linux:**
```bash
flutter build linux
```

## Project Structure

```
farm_mate/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── firebase_options.dart     # Firebase configuration
│   ├── models/                   # Data models
│   ├── providers/                # State management (Provider)
│   ├── screens/                  # UI screens
│   ├── services/                 # Business logic and utilities
│   ├── tools/                    # Helper tools
│   ├── utils/                    # Utility functions
│   └── widgets/                  # Reusable UI components
├── android/                      # Android native code
├── ios/                          # iOS native code
├── web/                          # Web build
├── windows/                      # Windows build
├── macos/                        # macOS build
├── linux/                        # Linux build
├── assets/                       # Images, icons, and other assets
├── test/                         # Unit and widget tests
├── pubspec.yaml                  # Flutter dependencies
├── .env.example                  # Environment variables template
└── .env                          # Environment variables (local only)
```

## Technologies & Dependencies

### Core Framework
- **Flutter 3.8.1+**: Cross-platform mobile and desktop framework
- **Dart 3.8.1+**: Programming language

### Firebase Services
- **firebase_core**: Core Firebase functionality
- **firebase_auth**: Authentication and user management
- **cloud_firestore**: Real-time NoSQL database
- **firebase_storage**: Cloud file storage
- **firebase_messaging**: Push notifications

### State Management
- **provider**: Efficient state management solution

### UI & Design
- **material_symbols_icons**: Material Design icons
- **google_fonts**: Google Fonts integration
- **flutter_svg**: SVG rendering
- **cached_network_image**: Image caching and loading
- **fl_chart**: Beautiful charts and graphs

### Data & Time
- **intl**: Internationalization and formatting
- **table_calendar**: Calendar widget
- **timezone**: Timezone support

### File & Media
- **image_picker**: Image selection and capture
- **path_provider**: System paths
- **pdf**: PDF generation

### Notifications
- **flutter_local_notifications**: Local notifications
- **timezone**: Timezone support for scheduled notifications

### Storage & Preferences
- **shared_preferences**: Local key-value storage

### Utilities
- **uuid**: Unique identifier generation
- **url_launcher**: URL launching
- **http**: HTTP client

## Configuration

### Firebase Emulator (Optional - for Development)

To use Firebase emulator during development:

```bash
# Terminal 1: Start Firebase emulator
firebase emulators:start

# Terminal 2: Enable emulator in your app
# (Update main.dart to connect to emulator)
flutter run
```

### Logging & Debugging

Enable verbose logging:

```bash
flutter run -v
```

## Testing

Run unit and widget tests:

```bash
flutter test
```

Run tests with coverage:

```bash
flutter test --coverage
```

## Deployment

### Android Play Store
1. Update version in `pubspec.yaml`
2. Generate release APK: `flutter build appbundle --release`
3. Upload to Google Play Console

### iOS App Store
1. Update version in `pubspec.yaml`
2. Generate release build: `flutter build ios --release`
3. Upload using Xcode or Transporter

## Environment Variables

The app uses environment variables for sensitive Firebase credentials. All variables are defined in `.env` file:

- Never commit `.env` to version control (it's in `.gitignore`)
- Copy `.env.example` and rename to `.env` for local development
- Configure environment variables in your CI/CD pipeline for automated deployments

## Troubleshooting

### Common Issues

**Issue**: `flutter pub get` fails
```bash
# Solution: Clean and retry
flutter clean
flutter pub get
```

**Issue**: Firebase initialization errors
```bash
# Solution: Reconfigure Firebase
flutterfire configure
```

**Issue**: Android build fails
```bash
# Solution: Update Gradle
cd android && ./gradlew clean
cd .. && flutter clean && flutter pub get
```

**Issue**: iOS build fails
```bash
# Solution: Update CocoaPods
cd ios && pod repo update && pod install && cd ..
flutter clean && flutter pub get
```

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/YourFeature`)
3. Commit your changes (`git commit -m 'Add YourFeature'`)
4. Push to the branch (`git push origin feature/YourFeature`)
5. Open a Pull Request

## Security & Best Practices

- **Never commit secrets**: `.env` file containing Firebase credentials is in `.gitignore`
- **Use environment variables**: All sensitive data should be in `.env`
- **Keep dependencies updated**: Regularly run `flutter pub outdated` and update packages
- **Code review**: All pull requests should be reviewed before merging
- **Testing**: Always write tests for new features
