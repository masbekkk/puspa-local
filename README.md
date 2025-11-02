# Local Flora Learning App 🌿

An educational Flutter mobile application that enables users to learn about local flora through interactive AR experiences, quizzes, and competitive gameplay.

## ✨ Features

### Phase 1: MVP Core Features ✅
- **QR Code Scanning** - Scan QR codes to access AR content with camera permissions
- **AR Visualization** - View 3D AR content of flora through WebView with ARKit/ARCore support
- **Flora Information Pop-up** - Learn about plants with detailed information (name, scientific name, health benefits, habitat)
- **Horizontal Navigation** - Swipe between AR view and Quiz sections
- **Basic Quiz** - Multiple question types (multiple choice, multiple answer, true/false) with answer validation

### Phase 2: Enhanced Quiz ✅
- **Animated Feedback** - Success animations with confetti, error animations with shake effects
- **Enhanced Scoring** - Point-based system with bonus points for consecutive correct answers
- **Streak Tracking** - Track consecutive correct answers for gamification
- **Detailed Results** - Comprehensive quiz results with accuracy, points, and performance metrics

### Phase 3: Multiplayer Features ✅
- **Room Creation** - Create multiplayer quiz rooms with customizable settings
- **Room Joining** - Join rooms via room code or browse available rooms
- **Local Network Discovery** - Discover and connect to rooms on local network
- **Real-time Synchronization** - Socket.IO-based real-time communication
- **Leaderboard** - Real-time leaderboard with rankings and score tracking
- **Player Management** - Username selection, player list, join/leave events

### Phase 4: Polish & Optimization ✅
- **UI/UX Refinements** - Consistent design system, smooth animations, improved navigation
- **Error Handling** - User-friendly error messages and retry mechanisms
- **Loading States** - Progress indicators and skeleton screens
- **Responsive Design** - Support for different screen sizes and orientations

## Project Structure

```
local_flora_app/
├── lib/
│   ├── main.dart              # App entry point
│   ├── models/                # Data models
│   ├── screens/               # Screen widgets
│   ├── widgets/               # Reusable UI components
│   ├── services/              # Business logic services
│   ├── providers/             # Riverpod state management
│   ├── utils/                 # Helper functions
│   └── constants/             # App constants (routes, themes)
├── ios/                       # iOS-specific configuration
├── android/                   # Android-specific configuration
├── PRD.md                     # Product Requirements Document
├── PLAN.md                    # Implementation Plan
└── AGENTS.md                  # AI Agent Guidelines
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- iOS: Xcode 12+ (for iOS development, ARKit support requires iOS 12+)
- Android: Android Studio (for Android development, ARCore support recommended)
- Device with camera for QR scanning
- AR-capable device (optional, for full AR experience)

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd local_flora_app
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure platform-specific settings:
   - **iOS**: Update `ios/Runner/Info.plist` with camera and network permissions (see `ios/Runner/Info.plist.example`)
   - **Android**: Update `android/app/src/main/AndroidManifest.xml` with permissions (see `android/app/src/main/AndroidManifest.xml.example`)

4. Run the app:
   ```bash
   flutter run
   ```

### Platform Setup

See `SETUP.md` for detailed platform-specific configuration instructions.

## Development

This project follows the implementation plan outlined in `PLAN.md`. Development is organized into phases:

1. **Phase 1: MVP Core Features** - QR scanning, AR WebView, Flora pop-up, Basic quiz
2. **Phase 2: Enhanced Quiz** - Animated feedback, Multiple question types
3. **Phase 3: Multiplayer Features** - Room creation, Network discovery, Leaderboard
4. **Phase 4: Polish & Optimization** - UI/UX refinements, Performance, Testing

See `PLAN.md` for detailed implementation steps and checklists.

## Documentation

- `PRD.md` - Complete product requirements and specifications
- `PLAN.md` - Step-by-step implementation plan
- `AGENTS.md` - Guidelines for AI agents working on this project

## 🛠 Tech Stack

- **Framework:** Flutter 3.0+ (Dart)
- **State Management:** Riverpod 2.4+
- **QR Scanning:** mobile_scanner 5.2+
- **WebView:** webview_flutter 4.4+ (AR/WebXR support)
- **Animations:** lottie 3.1+ (custom animations also implemented)
- **Database:** sqflite 2.3+ (for offline data storage)
- **Networking:** socket_io_client 2.0+ (real-time multiplayer)
- **Network Discovery:** network_info_plus 5.0+
- **Permissions:** permission_handler 11.3+
- **Utilities:** uuid, shared_preferences, url_launcher

## Platform Requirements

- **iOS:** 12.0+ (ARKit support recommended)
- **Android:** API 21+ (ARCore support recommended)

## 📱 Usage

### QR Code Scanning
1. Tap "Scan QR Code" on home screen
2. Grant camera permission if prompted
3. Point camera at QR code containing flora AR content URL
4. App automatically navigates to AR view

### AR Experience
1. After scanning QR code, AR content loads in WebView
2. Flora information pop-up appears automatically
3. Swipe horizontally to access quiz section

### Quiz
1. Navigate to quiz section from AR view
2. Answer questions (multiple choice, multiple answer, or true/false)
3. View animated feedback (success/error)
4. Track your score and streak
5. View detailed results at completion

### Multiplayer
1. Tap "Create Room" to host a multiplayer quiz
2. Set room name, max players, question count, and time limits
3. Share room code with other players
4. Players tap "Join Room" and enter room code
5. Host starts quiz when ready
6. Compete in real-time with leaderboard updates

## 📚 Documentation

- **PRD.md** - Complete product requirements and specifications
- **PLAN.md** - Detailed step-by-step implementation plan with checklists
- **AGENTS.md** - Guidelines for AI agents working on this project
- **SETUP.md** - Platform-specific setup instructions
- **PROJECT_STRUCTURE.md** - Project organization and architecture

## 🧪 Testing

The app includes:
- Unit tests for business logic
- Widget tests for UI components
- Integration tests for feature flows

Run tests with:
```bash
flutter test
```

## 🎯 Development Status

✅ **Phase 1: MVP Core Features** - Complete
✅ **Phase 2: Enhanced Quiz** - Complete  
✅ **Phase 3: Multiplayer Features** - Complete
✅ **Phase 4: Polish & Optimization** - Complete

All phases from the implementation plan are complete and ready for testing.

## 🤝 Contributing

This project follows the architecture and patterns defined in:
- `AGENTS.md` - Development guidelines
- `PLAN.md` - Implementation structure
- Flutter best practices

## 📝 Notes

- **AR Content**: Requires WebXR-compatible AR content served via URLs
- **Multiplayer**: Requires all devices on same local network (Wi-Fi)
- **Server**: Multiplayer functionality requires a Socket.IO server (see NetworkService for integration)

## 📄 License

[To be determined]

# puspa-local
