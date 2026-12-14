# AR-PUSPA

AR-PUSPA is a Flutter learning app for exploring plants through QR codes, web-based AR content, plant information, and quizzes. This repository currently uses sample plant data and an offline multiplayer prototype.

## First run

### What you need

- Flutter SDK with Dart `>=3.3.0 <4.0.0` (see `pubspec.yaml`).
- Android Studio and the Android SDK for Android development.
- A physical Android phone with USB debugging enabled for testing QR scanning.
- For iOS: a Mac with Xcode, CocoaPods, and an iPhone. See the iOS setup note below before testing the camera.
- Internet access to download dependencies and load external web content.

### Start the app

Open a terminal in the repository folder (`puspa-local`) and run:

```sh
flutter doctor
flutter pub get
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with an ID shown by `flutter devices`. If only one device is connected, you can use `flutter run`.

Resolve any Flutter or Android toolchain issues reported by `flutter doctor` first. For an Android phone, enable Developer options and USB debugging, connect it by USB, and accept the debugging prompt.

The app opens on the home screen. No account, API key, database setup, or backend server is needed for the sample plant and offline room flows.

### Platform notes

- **Android:** Camera and internet permissions are already declared in `android/app/src/main/AndroidManifest.xml`. Allow camera access when prompted in the app.
- **iOS:** The checked-in `ios/Runner/Info.plist` still needs an `NSCameraUsageDescription` entry before camera testing. Complete the `permission_handler` iOS camera configuration and configure signing in Xcode. This checkout also has no `ios/Podfile`; finish the Flutter iOS/CocoaPods setup on a Mac before running on an iPhone.
- **Web/desktop:** Use Android or iOS for the scan and WebView flow. The web WebView implementation is currently disabled in `lib/main.dart` and `pubspec.yaml`.

## Features

- QR scanning with camera permission prompts and invalid-code messages.
- An embedded WebView for opening plant content URLs.
- A dismissible plant information popup with common name, scientific name, description, health benefits, and habitat.
- **AR View** and **Quiz** tabs for matched plants.
- Multiple-choice, multiple-answer, and true/false sample questions.
- Animated answer feedback, streak bonuses, and a quiz results screen.
- Prototype competition screens: create/join rooms, room codes, player lists, and sample leaderboards.
- Light and dark themes based on the device setting.

## Try your first scan

1. Create a QR code containing one of the exact URLs below. Display it on another screen or print it.
2. Open the app and select the scan action from the home screen or bottom navigation.
3. Allow camera access and point the camera at the QR code.
4. For a matched plant, the app opens the **AR View** and **Quiz** tabs. Tap **Quiz** to try the questions.

| QR code text | Matched plant | Sample questions |
| --- | --- | --- |
| `https://example.com/ar/rose` | Rose (*Rosa damascena*) | 3 |
| `https://example.com/ar/lavender` | Lavender (*Lavandula angustifolia*) | 2 |
| `https://example.com/ar/ginger` | Ginger (*Zingiber officinale*) | 2 |

These are placeholder URLs used for matching the built-in data. They do not provide working AR scenes. A WebView error or missing AR content at these addresses does not mean the QR lookup failed. You can select the **Quiz** tab independently of the external page loading.

## What happens after a scan?

The QR code contains an HTTP or HTTPS URL. The app looks up that URL in `FloraService`; it does not identify a plant from a camera image or fetch plant details from an API.

| Scan result | App behavior |
| --- | --- |
| URL matches a sample plant | Opens the plant content screen with **AR View** and **Quiz** tabs. The WebView loads the plant's configured content URL. |
| HTTP/HTTPS URL has no plant match | Opens that URL directly in the WebView, without a matched plant popup or plant quiz. |
| Plain text or an unsupported URL scheme | Shows an **Invalid QR Code** dialog and allows another scan. |
| Camera access is denied | Explains that camera access is required and offers an **Open Settings** action. |

For a matched plant, the information popup is triggered after the WebView reports that the page has finished loading. Dismiss it to continue viewing the page, or use its quiz action. Switch sections using the tab buttons; horizontal swiping is disabled so touches reach the WebView.

AR rendering depends on the hosted page, WebView support, permissions, and device capabilities. The app's **AR Active** label reflects page loading; it does not verify that an AR session is running.

## Quizzes and results

Each sample plant has its own questions. Select an answer (or all applicable answers for a multiple-answer question), submit it, and continue through the quiz. Feedback includes correctness and an explanation where available.

A correct answer earns 10 points plus 2 points for each preceding answer in the current correct streak. For example, three consecutive correct answers earn 10, 12, and 14 points. A wrong answer earns 0 points and resets the streak. The results screen summarizes the score, accuracy, and timing.

## Competition mode

Open **Competition Options**, then choose **Create Room** or **Join Room** to explore the room screens.

The default mode is an offline prototype with room state held in app memory. It can add dummy players, and starting a room quiz currently opens a generated sample leaderboard. Room codes do not connect separate devices in this mode.

Socket.IO and network service code exists, but a complete synchronized multiplayer quiz is still unfinished. A shared Wi-Fi connection alone does not enable it; a compatible server and further integration are required.

## How the project works

```text
Home -> QR scanner -> URL validation -> FloraService lookup
  Matched plant -> AR View / Quiz tabs -> Quiz results
  Unmatched URL -> WebView only

Competition -> Create / Join room -> Prototype waiting room -> Sample leaderboard
```

Flutter builds the screens, Riverpod manages quiz and room state, `mobile_scanner` reads QR codes, and `webview_flutter` opens external content. Plant details and sample quizzes are defined in Dart. Database persistence and API-backed plant data are not implemented yet.

| Location | Purpose |
| --- | --- |
| `lib/main.dart` | App entry point and Riverpod scope |
| `lib/constants/` | Routes and theme |
| `lib/screens/` | Home, scanning, content, quiz, and competition screens |
| `lib/models/` | Plant, question, player, room, and leaderboard models |
| `lib/providers/` | Shared services and quiz/room state |
| `lib/services/flora_service.dart` | Sample plant data, questions, and URL matching |
| `lib/services/prototype_room_service.dart` | Offline room prototype |
| `lib/widgets/` | Popups, animations, navigation, and reusable UI |
| `android/`, `ios/` | Native platform configuration |

To connect a real plant experience, update the plant data and URL mapping in `lib/services/flora_service.dart`, supply a hosted content URL, and create a QR code for that URL. The hosted page must provide the actual 3D/AR experience.

## Troubleshooting

- **Phone not listed:** Check USB debugging, accept the phone's authorization prompt, and run `flutter devices` again.
- **Camera denied:** Enable camera access in the phone's app settings, then reopen the scanner.
- **Plant quiz missing:** Use one of the sample URLs above, or add the plant and its questions to `FloraService`.
- **Web content fails:** Check the phone's internet connection and the content URL. The sample `example.com` paths are placeholders.
- **Room cannot be joined from another phone:** The default room service is an in-memory prototype, so rooms are not shared across devices.

For development checks, use `flutter analyze` and `flutter test`. The existing `test/widget_test.dart` is still the starter counter test and references `MyApp`, while the app class is `LocalFloraApp`; it needs updating before it can validate this app.

See [PRD.md](PRD.md) for product requirements, [PLAN.md](PLAN.md) for the implementation plan, and [AGENTS.md](AGENTS.md) for contribution guidelines. These planning documents include intended features beyond the current prototype.
