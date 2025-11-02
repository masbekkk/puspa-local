# AI Agents Guide
## Local Flora Learning App

**Version:** 1.0  
**Last Updated:** 2024

---

## Project Overview

### Purpose
The Local Flora Learning App is an educational Flutter mobile application that enables users to learn about local flora through:
- QR code scanning to access AR content
- Interactive 3D AR visualization via WebView
- Gamified quiz experiences with animated feedback
- Real-time multiplayer quiz competitions over local network

### Scope
- **Platform:** iOS & Android (Flutter/Dart)
- **Target Users:** Students, educators, nature enthusiasts, families
- **Core Features:** QR scanning, AR WebView, flora information, quizzes, multiplayer competitions, leaderboards

### Documentation References
- **PRD.md** - Complete product requirements, features, user flows, and acceptance criteria
- **PLAN.md** - Detailed step-by-step implementation plan with phases and checklists

---

## Tech Stack

### Framework & Language
- **Flutter** (Dart SDK)
- **Minimum Versions:**
  - iOS: 12.0+
  - Android: API 21+ (Android 5.0)

### Key Dependencies
```yaml
# State Management
flutter_riverpod: ^2.4.0

# Core Features
mobile_scanner: ^3.5.0          # QR code scanning
webview_flutter: ^4.4.0         # WebView with AR support
lottie: ^3.0.0                  # Animations

# Data & Storage
sqflite: ^2.3.0                 # Local database
shared_preferences: ^2.2.2      # User preferences

# Networking
socket_io_client: ^2.0.3        # Real-time multiplayer
network_info_plus: ^5.0.0       # Network discovery

# Utilities
permission_handler: ^11.1.0     # Permissions
http: ^1.1.0                    # API calls (if needed)
```

### Platform-Specific
- **iOS:** ARKit, Camera permissions, Local network usage
- **Android:** ARCore, Camera permissions, Network security config

---

## Project Structure

```
local_flora_app/
├── lib/
│   ├── main.dart
│   ├── models/          # Data models (Flora, QuizQuestion, Player, QuizRoom)
│   ├── screens/         # Screen widgets (QR scanner, AR view, Quiz, Multiplayer)
│   ├── widgets/         # Reusable UI components
│   ├── services/        # Business logic (FloraService, NetworkService, etc.)
│   ├── providers/       # Riverpod state management
│   ├── utils/           # Helper functions and utilities
│   └── constants/       # App constants (routes, themes, etc.)
├── ios/                 # iOS-specific configuration
├── android/             # Android-specific configuration
├── PRD.md              # Product Requirements Document
├── PLAN.md             # Implementation Plan
└── AGENTS.md           # This file
```

---

## AI Agent Rules & Expectations

### General Principles

1. **Follow the Implementation Plan**
   - Adhere to the phase structure in `PLAN.md`
   - Complete checklists before marking tasks as done
   - Reference `PRD.md` for feature requirements and acceptance criteria

2. **Code Quality Standards**
   - Write clean, maintainable Dart code following Flutter best practices
   - Use meaningful variable and function names
   - Add comments for complex logic
   - Follow existing code style and patterns

3. **Architecture Compliance**
   - Use Riverpod for state management (not setState for complex state)
   - Follow the established folder structure
   - Keep services, models, and UI components separated
   - Use dependency injection through providers

4. **Testing Requirements**
   - Write unit tests for business logic
   - Write widget tests for UI components
   - Test on both iOS and Android when making platform-specific changes
   - Test AR functionality on supported devices

### Feature Implementation Rules

#### QR Code Scanning (Priority: P0)
- Use `mobile_scanner` package
- Always handle camera permissions gracefully
- Validate URLs before navigation
- Show clear error messages for invalid QR codes

#### WebView with AR Support (Priority: P0)
- Configure WebView for WebXR/WebAR standards
- Handle AR permissions (camera access)
- Support both ARKit (iOS) and ARCore (Android)
- Implement graceful degradation for non-AR devices
- Maintain AR session state during navigation

#### Flora Information Pop-up (Priority: P0)
- Display pop-up after AR content loads (not before)
- Include all required fields (name, scientific name, health benefits, habitat)
- Make dismissible with smooth animations
- Match QR code URL to correct flora data

#### Quiz Functionality (Priority: P0)
- Support all question types (multiple choice, true/false, image-based)
- Implement animated feedback for correct/wrong answers
- Use Lottie or similar for smooth animations
- Track scores and progress accurately

#### Multiplayer Features (Priority: P1)
- Use local network discovery (mDNS/NSD)
- Implement real-time synchronization via sockets
- Handle network disconnections gracefully
- Support 2-10 players per room
- Update leaderboard in real-time

### File Modification Rules

1. **Before Modifying Files**
   - Read the existing file completely
   - Understand the current implementation
   - Check for related files that might be affected

2. **When Creating New Files**
   - Place files in appropriate directories per project structure
   - Follow naming conventions (snake_case for files, PascalCase for classes)
   - Create corresponding test files when appropriate

3. **When Editing Existing Code**
   - Preserve existing functionality unless explicitly changing it
   - Update related documentation and tests
   - Maintain backward compatibility when possible

4. **Dependency Management**
   - Check `pubspec.yaml` before adding new dependencies
   - Use stable versions of packages
   - Update version constraints carefully
   - Document why new dependencies are needed

### Platform-Specific Considerations

#### iOS
- Always check `ios/Runner/Info.plist` for required permissions
- ARKit features require iOS 11.0+ on AR-capable devices
- Test camera permissions and local network usage

#### Android
- Check `android/app/src/main/AndroidManifest.xml` for permissions
- ARCore requires compatible devices (check feature availability)
- Network security config must allow local network access

### Communication & Documentation

1. **When Making Significant Changes**
   - Document the rationale in code comments
   - Update relevant sections of PLAN.md checklists
   - Note any deviations from the original plan

2. **Error Handling**
   - Always handle errors gracefully
   - Provide user-friendly error messages
   - Log errors for debugging (avoid sensitive data)

3. **Performance**
   - Consider memory usage (especially for AR and animations)
   - Optimize network calls and database queries
   - Test on low-end devices when possible

---

## `.agents/` Directory

### Purpose
The `.agents/` directory (if created) serves as a shared workspace for:
- Agent-specific configurations and contexts
- Intermediate work files and temporary artifacts
- Communication between multiple agents working on the project
- Agent-specific documentation and notes

### Multi-Agent Collaboration

If multiple AI agents are working on this project:

1. **Coordination**
   - Each agent should work on different features/phases to avoid conflicts
   - Use `.agents/` to share context and progress
   - Reference task assignments in this directory

2. **File Conflicts**
   - Agents should avoid simultaneous edits to the same files
   - If conflicts occur, communicate through `.agents/` directory
   - Prefer atomic changes over large multi-file refactors

3. **State Management**
   - Keep shared state in `.agents/` if needed for coordination
   - Document which agent owns which features
   - Update progress trackers in this directory

4. **Best Practices**
   - Create agent-specific subdirectories if needed (e.g., `.agents/agent-1/`)
   - Include timestamps and context in shared files
   - Clean up temporary files after task completion

---

## Development Phases

Agents should follow the phase structure from `PLAN.md`:

1. **Phase 1: MVP Core Features** (P0 - Critical)
   - QR scanning, AR WebView, Flora pop-up, Basic quiz, Navigation

2. **Phase 2: Enhanced Quiz** (P0 - Critical)
   - Animated feedback, Multiple question types, Scoring

3. **Phase 3: Multiplayer Features** (P1 - High)
   - Room creation, Network discovery, Real-time sync, Leaderboard

4. **Phase 4: Polish & Optimization** (P1 - High)
   - UI/UX refinements, Performance, Testing, Documentation

**Priority Guidelines:**
- Complete P0 features before moving to P1
- Complete current phase before starting next phase
- Use checklists to track progress

---

## Quick Reference

### Key Files to Reference
- `PRD.md` - Feature requirements and acceptance criteria
- `PLAN.md` - Implementation steps and checklists
- `pubspec.yaml` - Dependencies and project configuration
- `lib/main.dart` - App entry point and initialization

### Common Tasks

**Adding a New Screen:**
1. Create screen in `lib/screens/`
2. Add route in `lib/constants/routes.dart`
3. Update navigation logic
4. Create corresponding tests

**Adding a New Service:**
1. Create service in `lib/services/`
2. Register provider in `lib/providers/`
3. Inject dependencies via Riverpod
4. Write unit tests

**Adding a New Model:**
1. Create model in `lib/models/`
2. Implement `fromJson`/`toJson` if needed
3. Update related services
4. Update tests

---

## Questions or Issues?

If an AI agent encounters:
- **Ambiguous requirements:** Refer to `PRD.md` section 3 (Core Features)
- **Implementation questions:** Refer to `PLAN.md` for step-by-step guidance
- **Architecture questions:** Follow the project structure section above
- **Unknown dependencies:** Check `pubspec.yaml` and PLAN.md section 1.2

---

**Remember:** Always prioritize code quality, user experience, and following the established architecture patterns. When in doubt, refer to `PRD.md` and `PLAN.md` for guidance.

