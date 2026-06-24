# Sudoku Solver Flutter

A cross-platform Flutter Sudoku Solver based on the supplied product roadmap and screen-flow diagram.

## Implemented in this starter

- Splash, Home, Input Mode, Manual Entry, Solution/Explanation, Saved Puzzles, Settings, Statistics, Achievements, Profile and About screens.
- 9×9 entry grid with touch, mouse and hardware keyboard input.
- Conflict validation for rows, columns and 3×3 boxes.
- Backtracking solver with minimum-remaining-values heuristic.
- Basic explanation stream: deterministic naked singles followed by clearly labelled search fallback.
- Reset, clear, save, delete and reopen puzzle flows.
- Local persistence with `shared_preferences`.
- Light, dark and system theme modes.
- Responsive phone/tablet/desktop layouts.
- Accessibility semantics and visible keyboard focus.
- GitHub Actions build workflow for APK, AAB, Web, Windows, Linux and iOS archive verification.

## Prerequisites

- Flutter stable SDK (Dart 3.4+)
- Chrome for web testing
- Android Studio + Android SDK / emulator for Android testing
- Windows desktop development tools for Windows builds
- macOS + Xcode for iOS/macOS builds
- Linux desktop dependencies for Linux builds

## First-time setup

```bash
flutter create --platforms=android,ios,web,windows,macos,linux .
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

`flutter create` generates platform runner folders. It does not replace the application source in `lib/`.

## Run locally

### Chrome

```bash
flutter run -d chrome
```

### Android emulator

```bash
flutter emulators
flutter emulators --launch <emulator-id>
flutter devices
flutter run -d <android-device-id>
```

### Windows

```bash
flutter run -d windows
```

### Build release artifacts

```bash
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows --release
flutter build linux --release
flutter build ios --release --no-codesign
```

## Test

```bash
flutter test
flutter test integration_test
```

## Product boundaries

Image scanning/OCR, cloud sync, accounts, subscriptions and daily challenge services are represented as navigation-ready placeholders and are intentionally not implemented in this offline-first v1 codebase.
