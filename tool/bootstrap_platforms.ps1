$ErrorActionPreference = "Stop"
flutter create --platforms=android,ios,web,windows,macos,linux .
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
Write-Host "Platform runners, icons, and splash assets are ready."
