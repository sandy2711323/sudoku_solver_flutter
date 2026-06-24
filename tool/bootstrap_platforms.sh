#!/usr/bin/env bash
set -euo pipefail
flutter create --platforms=android,ios,web,windows,macos,linux .
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
echo "Platform runners, icons, and splash assets are ready."
