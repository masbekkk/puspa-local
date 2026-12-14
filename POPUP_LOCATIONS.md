# Popup Locations & AR Explanation

## AR Explanation Popup Location

**File:** `lib/widgets/flora_info_popup.dart`

This popup appears automatically after AR content loads and shows:
- **AR Interaction Hint**: Instructions on how to interact with the 3D model
- **Flora Information**: 
  - Common name (large header)
  - Scientific name (italicized)
  - Description (dummy text if empty)
  - Health benefits (list with checkmarks)
  - Habitat information (with location icon)
- **Action Buttons**: "Dismiss" and "Take Quiz"

### When It Appears
- After scanning a QR code and loading AR content
- Automatically shows after 2 seconds (web) or when page finishes loading (mobile)
- Can be dismissed by tapping outside or the close button

### How to Customize

**AR Explanation Text:**
Located at lines 133-161 in `lib/widgets/flora_info_popup.dart`:
```dart
Container(
  // AR Experience Note
  child: Text(
    'You can interact with the 3D model above by rotating, zooming, and tapping on hotspots.',
  ),
)
```

**Dummy Text for Description:**
Located at lines 169-173:
```dart
Text(
  widget.flora.description.isEmpty 
      ? 'This is a sample flora species for demonstration...' 
      : widget.flora.description,
)
```

## Quiz Popup/Flow

**Location:** After clicking "Take Quiz" button in the AR popup

**Flow:**
1. User scans QR code → AR content loads
2. Flora info popup appears (with AR explanation)
3. User clicks "Take Quiz" button
4. Navigates to Quiz screen (`lib/screens/quiz_screen.dart`)
5. Quiz questions are displayed from `widget.flora.quizQuestions`

### Quiz Data Location

**Dummy Quiz Questions:**
- Located in `lib/services/flora_service.dart` (lines 38-79 for Rose, etc.)
- Each flora has a `quizQuestions` list
- Questions include: multiple choice, true/false, multiple answer types

**Example Quiz Question Structure:**
```dart
QuizQuestion(
  id: 'q-rose-1',
  floraId: 'flora-001',
  question: 'What is the scientific name of the Rose?',
  type: QuestionType.multipleChoice,
  options: ['Rosa damascena', 'Rosa indica', ...],
  correctAnswers: [0],
  explanation: 'Explanation text here',
)
```

## Customization Guide

### To Change AR Explanation Text:
Edit `lib/widgets/flora_info_popup.dart` line 153

### To Change Flora Description (Dummy Text):
Edit `lib/services/flora_service.dart` - modify the `description` field in `_createMockRose()`, `_createMockLavender()`, etc.

### To Change Quiz Questions:
Edit `lib/services/flora_service.dart` - modify the `quizQuestions` list in each flora creation method

### To Add More Dummy Flora:
Add entries to `_mockFloraMap` in `lib/services/flora_service.dart`

