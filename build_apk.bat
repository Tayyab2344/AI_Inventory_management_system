@echo off
echo Building APK for Inventory Management System...
echo.

echo Step 1: Cleaning project...
flutter clean

echo Step 2: Getting dependencies...
flutter pub get

echo Step 3: Building APK (without NDK)...
flutter build apk --release --no-tree-shake-icons

echo.
echo APK build complete!
echo Check the build/app/outputs/flutter-apk/ directory for the APK file.
pause

