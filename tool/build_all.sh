#!/usr/bin/env bash
set -euo pipefail
flutter pub get
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build linux --release
echo "iOS/macOS need macOS. Windows needs Windows."
