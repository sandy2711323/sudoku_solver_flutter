$ErrorActionPreference = "Stop"
flutter pub get
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows --release
Write-Host "Builds completed. iOS/macOS require macOS; Linux requires Linux."
