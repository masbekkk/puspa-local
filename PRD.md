# Product Requirements Document (PRD)
## Local Flora Learning App

**Version:** 1.0  
**Date:** 2024  
**Platform:** Flutter (iOS & Android)

---

## 1. Executive Summary

The Local Flora Learning App is an educational mobile application that enables users to learn about local flora through interactive AR experiences, quizzes, and competitive gameplay. The app combines QR code scanning, WebView-based AR visualization, gamified learning, and real-time multiplayer quiz competitions to create an engaging educational experience.

---

## 2. Product Overview

### 2.1 Vision
Create an interactive, gamified learning platform that makes discovering and learning about local flora accessible, engaging, and social.

### 2.2 Target Users
- Students and educators (biology, environmental science)
- Nature enthusiasts and hobbyists
- Families exploring outdoor spaces
- Community groups and environmental organizations

### 2.3 Key Value Propositions
- Interactive AR visualization of flora
- Gamified learning through quizzes
- Social learning through competitive multiplayer mode
- Offline-capable local network multiplayer

---

## 3. Core Features & Requirements

### 3.1 QR Code Scanning
**Priority:** P0 (Critical)

#### Functional Requirements
- **FR-1.1:** App must scan QR codes containing URLs
- **FR-1.2:** QR scanner should be accessible from the main screen
- **FR-1.3:** Valid QR code detection should trigger automatic WebView navigation
- **FR-1.4:** Invalid QR codes should display an error message to the user
- **FR-1.5:** Support both camera-based scanning and image upload from gallery

#### Technical Requirements
- Use `mobile_scanner` or `qr_code_scanner` Flutter package
- Handle camera permissions gracefully
- Validate URL format before opening in WebView

#### User Experience
- Scanner should have clear visual feedback (scanning overlay, focus indicator)
- Loading state while processing QR code
- Clear error messages for permission denials or invalid codes

---

### 3.2 WebView with AR Support
**Priority:** P0 (Critical)

#### Functional Requirements
- **FR-2.1:** WebView must open URLs extracted from QR codes
- **FR-2.2:** WebView must support WebXR/WebAR standards for 3D AR content rendering
- **FR-2.3:** WebView should handle AR permissions (camera access for AR)
- **FR-2.4:** WebView must maintain AR session state during navigation
- **FR-2.5:** Support fullscreen AR mode with proper UI controls

#### Technical Requirements
- Use `webview_flutter` package with appropriate configuration
- Enable JavaScript and media access
- Configure WebView for WebXR API support
- Handle device orientation changes
- Support both iOS and Android AR capabilities (ARKit/ARCore)

#### AR-Specific Considerations
- WebView must expose device camera to web content
- Support for gyroscope and accelerometer data
- AR content should maintain tracking accuracy
- Handle low-light or poor tracking conditions gracefully

#### User Experience
- Smooth transition from QR scanner to WebView
- Loading indicator while AR content initializes
- Back button to return to scanner
- Fullscreen toggle option
- Clear indication when AR is active

---

### 3.3 Flora Information Pop-up
**Priority:** P0 (Critical)

#### Functional Requirements
- **FR-3.1:** After AR content loads, display an informational pop-up about the current flora
- **FR-3.2:** Pop-up must display:
  - Common name of the flora
  - Scientific name (binomial nomenclature)
  - Health benefits and medicinal properties
  - Description/characteristics
  - Habitat information
  - Fun facts (optional)
- **FR-3.3:** Pop-up should be dismissible (tap outside or close button)
- **FR-3.4:** Pop-up should auto-dismiss after 5-10 seconds (optional, user preference)
- **FR-3.5:** Pop-up content should be contextual to the AR content being viewed

#### Data Requirements
- Flora database or API integration
- Data matching mechanism (QR code URL → Flora identification)
- Offline data caching for common flora

#### User Experience
- Non-intrusive modal overlay
- Smooth animation (fade-in/slide-up)
- Readable typography and spacing
- Option to view full details in expanded view
- Visual connection between pop-up and AR content

---

### 3.4 Horizontal Scrolling Quiz Section
**Priority:** P0 (Critical)

#### Functional Requirements
- **FR-4.1:** After pop-up dismissal, enable horizontal scrolling (tab/swipe) to quiz section
- **FR-4.2:** Use tab-based navigation or swipeable page view
- **FR-4.3:** Quiz section should contain questions related to the current flora
- **FR-4.4:** Quiz questions should cover:
  - Flora identification
  - Health benefits
  - Habitat and characteristics
  - Usage and applications
- **FR-4.5:** Multiple question types:
  - Multiple choice (single answer)
  - Multiple choice (multiple answers)
  - True/False
  - Image-based identification

#### User Interface Requirements
- Horizontal scroll indicator (page dots or tabs)
- Smooth page transitions
- Clear visual separation between AR view and quiz section

#### User Experience
- Intuitive swipe gestures
- Visual feedback for navigation (tabs highlight active section)
- Progress indicator showing quiz completion

---

### 3.5 Quiz Functionality with Animated Feedback
**Priority:** P0 (Critical)

#### Functional Requirements
- **FR-5.1:** Quiz interface with question display and answer options
- **FR-5.2:** User can select answer(s) and submit
- **FR-5.3:** Immediate feedback animation upon answer submission:
  - **Correct Answer Animation:**
    - Green checkmark animation
    - Celebration effect (confetti, particles, or success animation)
    - Positive sound effect (optional)
    - Brief success message
  - **Wrong Answer Animation:**
    - Red X or shake animation
    - Visual indication of correct answer
    - Brief explanation or hint
    - Sound effect (optional)
- **FR-5.4:** Track quiz score and progress
- **FR-5.5:** Show results summary at quiz completion

#### Animation Requirements
- Smooth, polished animations (use Flutter animation packages like `rive`, `lottie`, or custom animations)
- Animations should be non-blocking (allow progression after animation completes)
- Configurable animation duration

#### User Experience
- Clear visual hierarchy for questions and answers
- Readable answer buttons with appropriate sizing
- Engaging animations that provide positive reinforcement
- Educational value in feedback (explain why answer was correct/incorrect)

---

### 3.6 Quiz Competition Rooms
**Priority:** P1 (High)

#### Functional Requirements
- **FR-6.1:** Users can create a quiz competition room
- **FR-6.2:** Room creator can:
  - Set room name
  - Choose quiz topic/category (or use current flora)
  - Set number of questions
  - Set time limit per question (optional)
  - Set maximum players
- **FR-6.3:** Room should have a unique room code/ID for joining
- **FR-6.4:** Room creator becomes the host/admin
- **FR-6.5:** Host can start the quiz when ready
- **FR-6.6:** Room automatically closes after quiz completion or host disconnects

#### User Experience
- Simple room creation flow
- Clear room code display (large, shareable)
- Waiting room UI showing connected players
- Host controls (start quiz, kick player - optional)

---

### 3.7 Local Network Multiplayer
**Priority:** P1 (High)

#### Functional Requirements
- **FR-7.1:** Room host acts as server on local network
- **FR-7.2:** Other users can discover and join rooms via local network
- **FR-7.3:** Join methods:
  - Room code entry
  - Room discovery (browse available rooms)
- **FR-7.4:** Real-time synchronization:
  - Player join/leave events
  - Quiz start signal
  - Answer submissions
  - Score updates
- **FR-7.5:** Support 2-10 players per room (configurable)
- **FR-7.6:** Handle network disconnections gracefully

#### Technical Requirements
- Use local network discovery (mDNS/Bonjour for iOS, NSD for Android)
- Implement WebSocket or TCP socket communication
- Use packages like `network_discovery` or custom implementation
- Handle network permission requests
- Support both Wi-Fi and Bluetooth (if feasible)

#### User Experience
- Clear indication of network status (connected/disconnected)
- List of available rooms with player count
- Smooth join process
- Real-time player list updates
- Connection status indicators

---

### 3.8 Leaderboard
**Priority:** P1 (High)

#### Functional Requirements
- **FR-8.1:** Display leaderboard during and after quiz competition
- **FR-8.2:** Show:
  - Player username/avatar
  - Current score
  - Rank/position
  - Accuracy percentage
- **FR-8.3:** Real-time score updates during quiz
- **FR-8.4:** Final leaderboard at quiz completion
- **FR-8.5:** Historical leaderboard (optional - track all-time winners)

#### User Experience
- Clean, readable table/card layout
- Highlight current user's position
- Animations when ranks change
- Share results option (optional)

---

## 4. User Flows

### 4.1 Primary Flow: AR Learning & Quiz
1. User opens app
2. User taps "Scan QR Code" button
3. Camera opens, user scans QR code
4. WebView opens with AR content
5. Flora information pop-up appears
6. User dismisses pop-up
7. User swipes horizontally to quiz section
8. User answers quiz questions
9. Feedback animations play for each answer
10. Quiz completion screen with score

### 4.2 Secondary Flow: Multiplayer Quiz Competition
1. User navigates to "Competition" menu
2. User taps "Create Room"
3. User configures room settings
4. Room code generated and displayed
5. Other users join via room code or discovery
6. Host starts quiz
7. All players answer questions simultaneously
8. Real-time leaderboard updates
9. Final leaderboard displayed
10. Results screen with winner announcement

---

## 5. Technical Architecture

### 5.1 Technology Stack
- **Framework:** Flutter (Dart)
- **State Management:** Provider, Riverpod, or Bloc (recommended: Riverpod)
- **QR Scanning:** `mobile_scanner` or `qr_code_scanner`
- **WebView:** `webview_flutter` with AR/WebXR support
- **Local Network:** Custom socket implementation or `network_discovery`
- **Animations:** `lottie`, `rive`, or Flutter's built-in animation widgets
- **Database:** Local: SQLite/Hive, Network: In-memory during session

### 5.2 Package Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  mobile_scanner: ^x.x.x  # QR code scanning
  webview_flutter: ^x.x.x  # WebView with AR support
  provider: ^x.x.x  # State management
  http: ^x.x.x  # API calls (if needed)
  sqflite: ^x.x.x  # Local database
  lottie: ^x.x.x  # Animations
  # Local network packages as needed
```

### 5.3 Platform-Specific Requirements
- **iOS:**
  - Info.plist camera permissions
  - ARKit support
  - Local network usage description
- **Android:**
  - Camera permissions in AndroidManifest.xml
  - ARCore support
  - Network security config for local network
  - INTERNET and ACCESS_NETWORK_STATE permissions

---

## 6. Data Model

### 6.1 Flora Data Structure
```dart
class Flora {
  String id;
  String commonName;
  String scientificName;
  String description;
  List<String> healthBenefits;
  String habitat;
  String imageUrl;
  String arContentUrl;  // QR code links to this
  List<QuizQuestion> quizQuestions;
}
```

### 6.2 Quiz Question Structure
```dart
class QuizQuestion {
  String id;
  String floraId;
  String question;
  QuestionType type;  // multipleChoice, trueFalse, etc.
  List<String> options;
  List<int> correctAnswers;  // Indices
  String explanation;
}
```

### 6.3 Room Structure
```dart
class QuizRoom {
  String roomId;
  String roomName;
  String hostId;
  List<Player> players;
  List<QuizQuestion> questions;
  RoomStatus status;  // waiting, inProgress, completed
  DateTime createdAt;
}
```

### 6.4 Player Structure
```dart
class Player {
  String playerId;
  String username;
  int score;
  double accuracy;
  Map<String, bool> answers;  // questionId -> isCorrect
}
```

---

## 7. UI/UX Guidelines

### 7.1 Design Principles
- Clean, nature-inspired color palette (greens, earth tones)
- Accessible typography (readable sizes, good contrast)
- Intuitive navigation (clear labels, familiar patterns)
- Smooth animations (enhance experience, don't distract)

### 7.2 Key Screens
1. **Home Screen:** QR scanner button, recent flora, competition menu
2. **AR View:** Fullscreen WebView with AR content
3. **Flora Info Pop-up:** Modal with flora details
4. **Quiz Screen:** Questions with answer options
5. **Competition Lobby:** Room creation/joining interface
6. **Competition Screen:** Live quiz with leaderboard
7. **Results Screen:** Final scores and rankings

---

## 8. Success Metrics

### 8.1 Engagement Metrics
- Number of QR codes scanned per user per session
- Quiz completion rate
- Average quiz score
- Competition room creation rate
- Average players per competition room

### 8.2 Learning Metrics
- Quiz accuracy improvement over time
- Number of unique flora learned
- Time spent in AR view

### 8.3 Technical Metrics
- WebView AR load time
- Network synchronization latency
- App crash rate
- Battery usage impact

---

## 9. Out of Scope (Future Considerations)

- User profiles and achievements
- Cloud-based leaderboards across devices
- Social features (friends, sharing)
- Offline AR content caching
- Voice narration for flora information
- Multiple language support
- Flora image recognition (AI-based identification)
- Integration with external learning management systems

---

## 10. Risks & Mitigations

### 10.1 Technical Risks
- **AR Performance:** WebView may not support all AR features
  - *Mitigation:* Test early, consider native AR integration as fallback
- **Local Network Reliability:** Network discovery may fail on some devices
  - *Mitigation:* Multiple join methods, clear error messaging
- **Battery Drain:** AR and camera usage consume battery
  - *Mitigation:* Optimize rendering, add power-saving modes

### 10.2 Product Risks
- **Low Adoption:** Users may not understand QR code → AR flow
  - *Mitigation:* Clear onboarding, tutorial videos
- **Network Fragmentation:** Different network setups may cause issues
  - *Mitigation:* Extensive testing, clear network requirements documentation

---

## 11. Development Phases

### Phase 1: MVP (Core Features)
- QR code scanning
- WebView with AR support
- Flora information pop-up
- Basic quiz functionality
- Horizontal navigation

### Phase 2: Enhanced Quiz
- Animated feedback
- Multiple question types
- Quiz scoring and results

### Phase 3: Multiplayer
- Room creation
- Local network discovery
- Real-time synchronization
- Leaderboard

### Phase 4: Polish & Optimization
- UI/UX refinements
- Performance optimization
- Bug fixes
- Testing and QA

---

## 12. Dependencies & Assumptions

### 12.1 Dependencies
- QR codes must contain valid URLs pointing to AR content
- AR content must be WebXR-compatible
- Users must be on the same local network for multiplayer
- Device must support AR (ARKit/ARCore)

### 12.2 Assumptions
- Target devices have cameras and AR capabilities
- Users have basic understanding of QR codes
- Local network is accessible (no enterprise restrictions)
- AR content is hosted and accessible

---

## 13. Acceptance Criteria

### 3.1 QR Code Scanning
- ✅ Successfully scans QR codes with URLs
- ✅ Handles invalid QR codes gracefully
- ✅ Requests camera permissions appropriately

### 3.2 WebView with AR
- ✅ Opens URLs in WebView
- ✅ AR content renders correctly
- ✅ AR tracking works smoothly

### 3.3 Flora Pop-up
- ✅ Displays after AR content loads
- ✅ Shows all required information
- ✅ Can be dismissed

### 3.4 Quiz Navigation
- ✅ Horizontal scrolling works smoothly
- ✅ Tab navigation is intuitive

### 3.5 Quiz Feedback
- ✅ Animations play for correct/incorrect answers
- ✅ Animations are smooth and engaging

### 3.6 Competition Rooms
- ✅ Users can create and join rooms
- ✅ Room code sharing works

### 3.7 Local Network
- ✅ Room discovery works on local network
- ✅ Multiple players can join
- ✅ Real-time updates function correctly

### 3.8 Leaderboard
- ✅ Displays scores in real-time
- ✅ Updates correctly during quiz
- ✅ Shows final rankings

---

## 14. Appendices

### 14.1 Glossary
- **AR (Augmented Reality):** Technology that overlays digital content on real-world view
- **WebXR:** Web standard for AR/VR experiences
- **mDNS:** Multicast DNS for local network discovery
- **Flora:** Plant life in a particular region

### 14.2 References
- Flutter WebView documentation
- WebXR specification
- ARKit/ARCore documentation
- Flutter local network packages

---

**Document Owner:** Product Team  
**Last Updated:** 2024  
**Next Review Date:** TBD

