# Proniva

**Proniva** is an accessible mobile and web learning application designed to help people improve their knowledge of pronouns and use them confidently in everyday situations. This solution provides simple explanations and topic-based practice to support communication skills.

Users can record pronoun practice through a focused mobile interface, complete a relevant activity, and view their results or saved progress.

---

## Android APK

- **Release APK:** [`apk/proniva-1.0.0.apk`](./apk/proniva-1.0.0.apk) (`50.45 MB`, version `1.0.0+1`)
- **Gradle Output:** `Source-Code/build/app/outputs/flutter-apk/app-release.apk`
- **Localhost Download (when local server is active):** `http://localhost:8090/app-release.apk`

### Install on Android

1. **Via ADB (USB Debugging enabled):**
   ```powershell
   adb install -r "apk/proniva-1.0.0.apk"
   ```
2. **Direct on Device:**
   Transfer `proniva-1.0.0.apk` to your Android device (or download it from `http://localhost:8090/app-release.apk`), open the file, and allow installation from your browser/file manager if prompted.

### Rebuild the APK from Source

```powershell
cd Source-Code
flutter pub get
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\proniva-1.0.0.apk -Force
```

> **Note:** Release builds currently use the Flutter debug signing configuration. Configure a production keystore before publishing to Google Play.

---

## Key Features

- **Flexible Authentication:** Sign in with any valid email address, create a local account with password strength validation, or continue in Guest Mode.
- **Structured Pronoun Modules:** Dedicated learning cards and lessons for Personal (subject/object), Possessive, Reflexive, Demonstrative, Relative, Interrogative, Indefinite, and Reciprocal pronouns.
- **Interactive Practice Activities:**
  - 4-option Multiple-Choice Quizzes with hints, automatic scoring, and instant feedback
  - Fill-in-the-Blank word-bank exercises
  - Sentence Correction grammar-fix drills
  - Daily Practice challenges and goals
  - Comprehensive Final Assessment across all 8 pronoun types
- **Level Modes & Real-Life Conversations:** Beginner Tutorial & Beginner Mode, Advanced Mode, and situational dialogues for School, Home, Workplace, and Social contexts.
- **Pronunciation Studio:** Phonetic guides, audio playback triggers, and communication examples.
- **Progress, Gamification & Discovery:** Personalized dashboard with weekly activity and topic mastery charts, performance reports, XP/streaks/badges/rewards, bookmarks, search across topics/examples/questions, and smart lesson recommendations.
- **Responsive & Accessible Design:** Adapts across mobile (`NavigationBar`), tablet (`NavigationRail`), and desktop (extended `NavigationRail`), with high-contrast mode, large text scaling, keyboard navigation, and screen-reader semantics.

---

## Technical Stack

| Layer | Technology |
| :--- | :--- |
| **Framework** | Flutter (Material Design, Android & Web targets) |
| **Language** | Dart (`>=3.4.0 <4.0.0`) |
| **State Management** | `ChangeNotifier` (`AppState` in `Source-Code/lib/state/app_state.dart`) |
| **Local Storage & DB** | `shared_preferences` (`^2.3.2`), `PronivaDatabaseService`, `StorageService` |
| **Authentication & Security** | Salted SHA-256 hashing (1,000 iterations) & constant-time verification (`AuthSecurity`) |
| **Domain Services** | `PronounSearchService`, `RecommendationEngine`, `PronunciationService` |
| **Testing & Quality** | `flutter_test` (55 unit & widget tests in `Source-Code/test/proniva_test.dart`), `flutter_lints` (`^5.0.0`) |
| **Build Tooling** | Gradle (`assembleRelease`) for Android APK, Flutter Web compiler |

---

## Application Workflow

```mermaid
flowchart LR
    A["Launch Proniva"] --> B["Sign In (Any Email) / Register / Guest"]
    B --> C["Home Dashboard"]
    C --> D["Choose Topic or Mode\n(Learn, Beginner, Advanced, Conversations)"]
    D --> E["Study Explanations,\nExamples & Pronunciation"]
    E --> F["Complete Activity\n(Quiz, Fill-in-Blank, Correction, Daily, Final)"]
    F --> G["Record Attempt & Score\n(AppState + Local DB)"]
    G --> H["View Progress Dashboard,\nCharts, Badges & Recommendations"]
```

### Step-by-Step User & Data Flow

1. **Authentication (`LoginScreen` / `RegisterScreen`):**
   - Users enter any valid email and password to sign in directly (auto-creating a local profile if new), register a new account, or enter Guest Mode.
   - `AppState` manages session state and persists user records via `StorageService` / `PronivaDatabaseService`.
2. **Topic Selection & Learning (`HomeScreen` / `LearnScreen` / `PronounLearningModuleScreen`):**
   - Users browse pronoun categories, use `SearchScreen` to find specific lessons or questions, or follow personalized suggestions from `RecommendationEngine`.
   - Lessons present simple definitions, real-life examples, and `PronunciationStudioScreen` audio cues.
3. **Practice & Assessment (`PracticeScreen`, `InteractiveQuizScreen`, `FillInBlankScreen`, `SentenceCorrectionScreen`, `DailyPracticeScreen`, `FinalAssessmentScreen`):**
   - Users complete targeted exercises and receive immediate feedback, hints, and automatic scoring.
4. **Recording & Progress Tracking (`AppState` -> `ProgressScreen` / `PerformanceReportScreen` / `GamificationHubScreen`):**
   - Every completed activity records attempts, updates topic mastery, awards XP/badges/streaks, and saves bookmarks locally.
   - Users review visual charts, performance reports, and recommended next topics on their dashboard.

---

## Project Structure

```text
test application/
├── apk/
│   ├── proniva-1.0.0.apk       # Built Android release APK
│   └── README.md               # APK build & install notes
├── Source-Code/
│   ├── android/                # Android Gradle & manifest configuration
│   ├── lib/
│   │   ├── data/               # Curriculum, quizzes, exercises & conversations
│   │   ├── models/             # Data models (User, Topic, Attempt, Achievement, etc.)
│   │   ├── screens/            # UI screens (Auth, Learn, Practice, Progress, etc.)
│   │   ├── services/           # AuthSecurity, Database, Storage, Search, Recommendations, Audio
│   │   ├── state/              # AppState (ChangeNotifier)
│   │   ├── theme/              # AppTheme & accessibility styling
│   │   └── widgets/            # Reusable cards, charts & responsive layout helpers
│   ├── test/
│   │   └── proniva_test.dart   # 55 unit and widget tests
│   ├── web/                    # Web entry & PWA manifest
│   └── pubspec.yaml            # Flutter dependencies & SDK constraints
└── README.md                   # Project & APK documentation
```
