# Personal Vault — Setup Guide

## Prerequisites

1. **Flutter SDK 3.16+** — [Install Flutter](https://docs.flutter.dev/get-started/install)
2. **Android Studio** (for Android emulator and SDK) or **Xcode** (for iOS)
3. **VS Code** or **Android Studio** as IDE

## First-Time Setup

### 1. Install Flutter

**Windows:**
```powershell
# Download from https://docs.flutter.dev/get-started/install/windows
# Extract to C:\flutter
# Add C:\flutter\bin to your PATH

flutter doctor
```

**macOS:**
```bash
brew install --cask flutter
flutter doctor
```

### 2. Clone and Setup

```bash
cd "C:\Users\USER\Desktop\mobile app"
flutter pub get
```

### 3. Download Inter Font

The app uses Inter font. Download from [Google Fonts](https://fonts.google.com/specimen/Inter):
- Place `Inter-Regular.ttf` (400) in `assets/fonts/`
- Place `Inter-Medium.ttf` (500) in `assets/fonts/`
- Place `Inter-SemiBold.ttf` (600) in `assets/fonts/`
- Place `Inter-Bold.ttf` (700) in `assets/fonts/`

Or use Google Fonts package (already included) which downloads at runtime.

### 4. Run the App

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web (for UI development only — no encryption)
flutter run -d chrome
```

### 5. Run Code Generation (when models change)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Project Structure

```
lib/
  main.dart                     Entry point
  app/
    app.dart                    MaterialApp configuration
    router/                     GoRouter navigation
    theme/                      Lumizec dark/light themes
  core/
    constants/                  App-wide constants (no secrets)
    errors/                     Exception hierarchy + Result type
    extensions/                 BuildContext, String extensions
    utilities/                  SecureLogger, Validators
    security/                   (Stage 3-4) Crypto, KDF, key management
    database/                   (Stage 3) Drift + SQLCipher
    platform/                   (Stage 4) Keystore, biometrics
  features/
    onboarding/                 Welcome, master password, biometric setup
    authentication/             Lock screen, vault unlock
    vault/                      Dashboard, vault management
    folders/                    Folder explorer, CRUD
    records/                    Record detail, CRUD, custom fields
    search/                     Global search
    settings/                   App settings, security config
    backup/                     (Stage 6) Export/import
  shared/
    widgets/                    Reusable UI components
docs/
  architecture/                 ADRs, schema, key hierarchy
```

## Development Notes

- **Dark theme** is the default (appropriate for a security app)
- All TODO comments reference their implementation stage
- No encryption is implemented yet — that's Stage 3-4
- The app navigates through all screens in placeholder mode
- Flutter `very_good_analysis` lints are enforced
