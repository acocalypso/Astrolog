#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
flutter create --no-pub --platforms=android,ios --org de.acocalypso --project-name astrolog "$tmp/astrolog"
for platform in android ios; do
 if [ ! -d "$platform" ]; then cp -R "$tmp/astrolog/$platform" .; fi
done
flutter pub get
dart run tool/branding.dart
