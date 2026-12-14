# App Icon Setup Guide for AR-PUSPA

## App Name Updated
The app name has been changed to **AR-PUSPA** in all relevant files:
- ✅ `pubspec.yaml` - Description updated
- ✅ `lib/main.dart` - App title updated
- ✅ `android/app/src/main/AndroidManifest.xml` - Android label updated
- ✅ `web/index.html` - Web title and meta tags updated
- ✅ `web/manifest.json` - Web app name updated

## App Icon Setup Steps

### 1. Add Your Icon Image

Place your app icon image (the blue flower with "AR - PUSPA" text) in the assets folder:

```bash
# Copy your icon image to:
assets/app_icon.png
```

**Requirements:**
- **Format:** PNG (recommended) or JPG
- **Size:** At least 1024x1024 pixels (square)
- **Content:** Your blue flower logo with "AR - PUSPA" text

### 2. Generate App Icons

After adding the icon image, run:

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

This will automatically generate all required icon sizes for:
- Android (multiple densities)
- iOS (multiple sizes)
- Web (favicon and PWA icons)

### 3. Manual Icon Placement (Alternative)

If you prefer to manually place icons, replace the files in:

**Android:**
- `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` (72x72)
- `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` (48x48)
- `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` (96x96)
- `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` (144x144)
- `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (192x192)

**Web:**
- `web/favicon.png` (any size, ideally 32x32 or 48x48)
- `web/icons/Icon-192.png` (192x192)
- `web/icons/Icon-512.png` (512x512)

**iOS:**
- iOS icons will be generated when you build for iOS, or manually add to `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

## Current Icon Configuration

The `pubspec.yaml` has been configured with:
- Image path: `assets/app_icon.jpg`
- All platforms enabled (Android, iOS, Web)
- Icons successfully generated! ✓

## After Setup

1. **Clean and rebuild:**
   ```bash
   flutter clean
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

2. **Test the icon:**
   - Android: `flutter run` on Android device/emulator
   - Web: Check the browser tab favicon
   - iOS: Build for iOS to see the icon

## Notes

- The icon image should be square (1:1 aspect ratio)
- High resolution (1024x1024 or larger) works best
- Transparent background is recommended for adaptive icons
- The icon will automatically be resized for different platforms

