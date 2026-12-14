#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
flutter --version
dart format --output=none --set-exit-if-changed .
flutter pub get
flutter analyze --fatal-infos
flutter test
