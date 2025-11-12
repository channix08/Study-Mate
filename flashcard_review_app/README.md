# Flashcard Review App

Your personal study companion for managing flashcards, quizzes, and rich study notes in one Flutter application.

## Overview

The app combines three study workflows:

- **Flashcards** – build decks, add two-sided cards, and launch study sessions that support multi-deck review, card shuffling, and review progress tracking.
- **Quizzes** – curate multiple-choice quizzes, configure timers, shuffle questions, and review attempt history with automatic scoring.
- **Notes** – draft detailed notes with subjects, tags, and favorites, then filter, pin, and preview them quickly.

State is managed with `provider`, data is stored locally using `SharedPreferences` (flashcards/quizzes) and `Hive` (notes), so everything works offline after the first launch.

## Tech Stack

- Flutter (Material 3 UI)
- Provider (state management)
- Hive & SharedPreferences (local persistence)
- Dart 3+

## Prerequisites

- Flutter SDK installed and added to your PATH (`flutter doctor` should show no unresolved issues)
- A code editor (Android Studio, VS Code, etc.)
- Optional: Xcode for iOS builds, Android Studio/SDK for Android builds

## Getting Started

```bash
git clone <repository-url>
cd flashcard_review_app
flutter pub get
flutter run
```

> Tip: Run `flutter doctor` first to confirm all required tooling is available on your machine.

### Running on Different Platforms

- **Android**: connect a device or start an emulator, then run `flutter run`.
- **iOS**: open `ios/Runner.xcworkspace` in Xcode or run `flutter run` on a configured simulator.
- **Web**: run `flutter run -d chrome`.
- **Desktop (Windows/macOS/Linux)**: enable desktop support (`flutter config --enable-windows-desktop`, etc.) and then run the app.

## Usage Guide

### 1. Flashcards

- **Create a deck**: Go to the `Flashcards` tab → tap `+` → enter deck name and optional description.
- **Add cards**: Open a deck → add cards with front/back content.
- **Edit or delete**: Long-press a deck or use the three-dot menu to edit details or remove it. Cards inside a deck have similar controls.
- **Study mode**: Tap the graduation-cap floating button, select one or more decks, choose ordered or shuffled playback, and start reviewing. Each reviewed card updates its review stats.

### 2. Quizzes

- **Create a quiz**: In the `Quizzes` tab, tap `+`, name your quiz, and optionally add a description.
- **Add questions**: Open a quiz to launch the editor, then add multiple-choice questions with the correct answer and optional explanations.
- **Take a quiz**: Tap the play button, select one or more quizzes, configure shuffle and timer options, and begin. When finished, the score and time taken are saved as an attempt.
- **Review history**: Each quiz card shows attempt counts and average score so you can track improvement.

### 3. Notes

- **Create notes**: Switch to the `Notes` tab → tap `+` → compose content with title, subject, tags, and mark as pinned or favorite.
- **Organize**: Use the filter icon to view all notes, pinned, favorites, or filter by specific subject/tag. Search works across title, content, subjects, and tags.
- **Preview & edit**: Tap a note to edit it, or use the preview icon for a quick reader-friendly view. Actions menu lets you pin, favorite, or delete quickly.

## Data & Storage

- Flashcards and quizzes persist using `SharedPreferences` (JSON encoded).
- Notes persist using `Hive` boxes (`notes` box) for structured, reactive storage.
- No cloud sync is built in; data remains on the device. To migrate or back up, copy the application storage (e.g., via platform-specific file paths).

## Project Structure Highlights

- `lib/main.dart` – application entry point and provider wiring.
- `lib/providers/` – business logic for decks, quizzes, and notes.
- `lib/screens/` – Flutter UI screens: home, quiz list/editor, study flow, note list/editor, etc.
- `lib/models/` – data models with serialization helpers.

## Common Tasks

- **Reset local data**: Delete the app from the device/simulator or clear app storage. (Be aware this removes all decks/quizzes/notes.)
- **Update dependencies**: Run `flutter pub upgrade`.
- **Run tests**: `flutter test`.
- **Generate release builds**:
  - Android: `flutter build apk` or `flutter build appbundle`
  - iOS: `flutter build ios`
  - Web: `flutter build web`

## Troubleshooting

- **Nothing loads on first launch**: Providers load data asynchronously; ensure `WidgetsFlutterBinding.ensureInitialized()` runs before `Hive.initFlutter()` (already handled in `main.dart`).
- **Hot reload doesn’t show data changes**: Providers persist to disk; if you edit models, delete persisted storage to prevent schema mismatch.
- **Hive errors on desktop/web**: For desktop, ensure Hive boxes are opened only after `Hive.initFlutter()`. Web support for Hive requires the `hive_web` adapter; currently the notes module is designed for mobile/desktop targets where Hive is supported.

## Contributing

1. Fork or create a feature branch.
2. Run `flutter format .` and `flutter analyze` before opening a pull request.
3. Include screenshots or screen recordings for UI changes when possible.

## License

Specify your license here (e.g., MIT). If none yet, add a `LICENSE` file or update this section.

---

Happy studying! 🎓
