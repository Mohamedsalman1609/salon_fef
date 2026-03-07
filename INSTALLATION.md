# Flutter Salon Billing POS - Installation Guide

## Complete Setup Instructions

This guide will help you set up and run the Flutter version of the Male Salon Billing POS system.

## Prerequisites

Before you begin, ensure you have the following installed:

1. **Flutter SDK** (3.10.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Verify installation: `flutter doctor`

2. **Android Studio** (for Android development)
   - Download from: https://developer.android.com/studio
   - Install Flutter and Dart plugins

3. **Xcode** (for iOS development, macOS only)
   - Download from Mac App Store
   - Install iOS SDK

4. **VS Code** (recommended) or Android Studio
   - Install Flutter extension

## Step-by-Step Installation

### 1. Create Flutter Project

```bash
# Create a new Flutter project
flutter create salon_billing_pos

# Navigate to project directory
cd salon_billing_pos
```

### 2. Copy Files

Copy all files from the `/flutter` directory structure:

```
lib/
├── main.dart
├── models/
│   ├── service.dart
│   ├── staff.dart
│   ├── cart_item.dart
│   ├── customer.dart
│   ├── salon_settings.dart
│   └── bill.dart
├── screens/
│   ├── billing_screen.dart
│   ├── admin_login_screen.dart
│   ├── admin_settings_screen.dart
│   └── bill_preview_screen.dart
├── widgets/
│   ├── custom_button.dart
│   ├── custom_card.dart
│   ├── custom_input.dart
│   ├── custom_select.dart
│   ├── custom_toggle.dart
│   ├── service_card.dart
│   └── cart_item_card.dart
├── services/
│   ├── storage_service.dart
│   └── auth_service.dart
├── providers/
│   ├── billing_provider.dart
│   └── admin_provider.dart
└── theme/
    └── app_theme.dart
```

### 3. Update pubspec.yaml

Replace your `pubspec.yaml` with the provided one, or manually add these dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  intl: ^0.18.1
  uuid: ^4.2.1
  image_picker: ^1.0.5
  printing: ^5.11.1
  pdf: ^3.10.7

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  hive_generator: ^2.0.1
  build_runner: ^2.4.7
```

### 4. Install Dependencies

```bash
# Get all dependencies
flutter pub get

# Run code generation (if needed)
flutter pub run build_runner build
```

### 5. Configure Platform-Specific Settings

#### Android Configuration

Edit `android/app/build.gradle`:

```gradle
android {
    compileSdkVersion 33  // Update if needed
    
    defaultConfig {
        minSdkVersion 21   // Minimum Android 5.0
        targetSdkVersion 33
    }
}
```

Edit `android/app/src/main/AndroidManifest.xml` to add permissions:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

#### iOS Configuration

Edit `ios/Runner/Info.plist` to add permissions:

```xml
<key>NSCameraUsageDescription</key>
<string>We need camera access to upload service images</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to upload service images</string>
```

## Running the App

### On Android Emulator

```bash
# List available devices
flutter devices

# Run on Android emulator
flutter run
```

### On iOS Simulator (macOS only)

```bash
# Run on iOS simulator
flutter run -d 'iPhone 14'
```

### On Physical Device

```bash
# Enable USB debugging on Android device
# Connect via USB

flutter run
```

### Run in Release Mode

```bash
# For better performance
flutter run --release
```

## Building for Production

### Android APK

```bash
# Build debug APK
flutter build apk

# Build release APK (smaller size, production-ready)
flutter build apk --release

# Output location: build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle (for Google Play Store)

```bash
flutter build appbundle --release

# Output location: build/app/outputs/bundle/release/app-release.aab
```

### iOS IPA (macOS only)

```bash
# Build release IPA
flutter build ios --release

# Then archive in Xcode:
# 1. Open ios/Runner.xcworkspace in Xcode
# 2. Product > Archive
# 3. Distribute App
```

## Default Credentials

- **Username**: `admin`
- **Password**: `admin123`

## Features Checklist

✅ Complete billing workflow with cart management
✅ Admin login gate with session management
✅ Service CRUD with image upload support
✅ Staff CRUD with active/inactive status
✅ Customer auto-fetch by phone number
✅ Save new customers to local database
✅ Change/balance return calculation
✅ Split payment support (Cash + UPI)
✅ Discount validation (2-20%, admin-only)
✅ GST toggle and calculation
✅ Bill preview with thermal printer format
✅ PDF generation and printing
✅ Compact UI optimized for tablets
✅ Dark theme with gold accents
✅ Offline-first with local storage
✅ Customer history tracking

## Troubleshooting

### Issue: Dependencies not installing

```bash
flutter clean
flutter pub get
```

### Issue: Build errors

```bash
flutter clean
rm -rf build/
flutter pub get
flutter run
```

### Issue: Image picker not working

Ensure you've added the required permissions to `AndroidManifest.xml` and `Info.plist`.

### Issue: Printing not working

The `printing` package requires a real device or proper emulator setup. Test on a physical device for best results.

### Issue: App crashes on startup

Check that all files are in the correct directory structure and that `main.dart` is importing all required packages.

## Performance Optimization

### For Tablets

The app is optimized for 7-10" tablets in landscape mode. Recommended screen size: 1024x600 or higher.

### For Smooth Performance

1. Run in release mode: `flutter run --release`
2. Enable hardware acceleration on emulators
3. Use real devices for testing

## Storage & Data

### Local Storage Location

- **Android**: `/data/data/com.yourcompany.salon_billing_pos/shared_prefs/`
- **iOS**: App sandbox

### Data Persistence

All data is stored locally using:
- `shared_preferences`: Settings, auth, and simple data
- Mock customer database in localStorage

### Clear All Data

To reset the app (for testing):

```dart
// In your code
await _storageService.clearAllData();
```

Or uninstall and reinstall the app.

## Deployment Checklist

Before deploying to production:

- [ ] Change app name in `pubspec.yaml`
- [ ] Update app icon (use flutter_launcher_icons package)
- [ ] Update package name in `AndroidManifest.xml`
- [ ] Update bundle identifier in Xcode
- [ ] Change default admin password
- [ ] Test on multiple devices
- [ ] Build release versions
- [ ] Test printing functionality
- [ ] Backup default data

## Support & Customization

### Change Theme Colors

Edit `lib/theme/app_theme.dart`:

```dart
static const Color primaryAccent = Color(0xFFEAB308); // Your color
```

### Add More Services

Edit `lib/services/storage_service.dart` in `_initializeDefaultData()` method.

### Change Default Settings

Edit the `defaultSettings` object in `storage_service.dart`.

## License

Proprietary - For salon business use only.

## Version

Current version: **2.0.0**

Last updated: January 2025
