# Setup Instructions

This document provides step-by-step instructions for setting up the Local Flora Learning App project.

## Initial Setup

### 1. Create Flutter Project

If you haven't already created the Flutter project structure, run:

```bash
flutter create local_flora_app
cd local_flora_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Verify Flutter Setup

```bash
flutter doctor
```

Make sure all required components are installed and configured.

## Platform Configuration

### iOS Configuration

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select the `Runner` project in the navigator
3. Select the `Runner` target
4. Go to the "Info" tab
5. Add the following keys to `Info.plist`:

   - **NSCameraUsageDescription**: "This app needs camera access to scan QR codes and view AR content."
   - **ARKit**: Add array with "ARWorldTracking" string
   - **NSLocalNetworkUsageDescription**: "This app uses local network for multiplayer quiz competitions."
   - **NSBonjourServices**: Add array with "_floraquiz._tcp" string

6. In `ios/Podfile`, ensure minimum iOS version is set:
   ```ruby
   platform :ios, '12.0'
   ```

7. Run `pod install` in the `ios` directory:
   ```bash
   cd ios
   pod install
   cd ..
   ```

### Android Configuration

1. Update `android/app/src/main/AndroidManifest.xml`:
   - Add camera permission
   - Add network permissions
   - Add ARCore feature (optional)
   - Reference network security config

2. Create `android/app/src/main/res/xml/network_security_config.xml`:
   - Copy from the example file in this project
   - This allows local network access for multiplayer

3. Update `android/app/build.gradle`:
   - Set `minSdkVersion 21`
   - Configure other build settings as needed

4. Update `android/build.gradle` if needed for any additional configurations

## Verification

### Run on iOS Simulator/Device

```bash
flutter run -d ios
```

### Run on Android Emulator/Device

```bash
flutter run -d android
```

## Project Structure

The project follows this structure:

```
local_flora_app/
├── lib/
│   ├── main.dart
│   ├── models/          # Data models
│   ├── screens/         # Screen widgets
│   ├── widgets/         # Reusable components
│   ├── services/        # Business logic
│   ├── providers/       # Riverpod providers
│   ├── utils/           # Utilities
│   └── constants/       # Constants (routes, themes)
├── ios/                 # iOS-specific files
├── android/             # Android-specific files
└── test/                # Test files
```

## Next Steps

1. Review `PRD.md` for product requirements
2. Review `PLAN.md` for implementation plan
3. Review `AGENTS.md` for development guidelines
4. Start implementing features according to Phase 1 in `PLAN.md`

## Troubleshooting

### Common Issues

1. **Dependencies not installing:**
   ```bash
   flutter clean
   flutter pub get
   ```

2. **iOS build issues:**
   ```bash
   cd ios
   pod deintegrate
   pod install
   cd ..
   ```

3. **Android build issues:**
   - Ensure Android SDK is properly configured
   - Check `build.gradle` configurations
   - Verify minimum SDK version

4. **Camera permission issues:**
   - Verify permissions are added to platform-specific files
   - Test on real device (simulator may have limitations)

## Development Workflow

1. Create feature branch
2. Implement feature according to PLAN.md
3. Write tests
4. Update documentation
5. Submit for review

For detailed implementation steps, see `PLAN.md`.

