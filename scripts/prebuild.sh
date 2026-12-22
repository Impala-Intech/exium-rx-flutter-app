#!/bin/bash
set -e


echo "Running Flutter prebuild..."

flutter pub get
flutter clean
dart run build_runner build --delete-conflicting-outputs

echo "Prebuild completed."