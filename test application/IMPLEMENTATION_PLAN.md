# IMPLEMENTATION_PLAN.md — Proniva

## 1. Goal

**Proniva** (`com.example.proniva`) is an accessible, offline-first Flutter mobile application that helps learners strengthen their knowledge and everyday use of pronouns. It pairs plain-language topic explanations and real-life examples with topic-based interactive activities, guided practice session recording, and persistent local results and progress tracking.

---

## 2. Screens & Navigation

### Bottom Navigation (`NavigationBar`, 4 destinations)

| Tab | Screen | One-Line Purpose |
|---|---|---|
| Home | `HomeScreen` | Daily overview with quick-start topic cards, streak/accuracy snapshot, and recent practice summary. |
| Learn | `LearnScreen` | Searchable and filterable library of everyday pronoun topics with completion badges. |
| Practice | `PracticeScreen` | Hub to launch a topic quiz or record a guided everyday pronoun practice session. |
| Progress | `ProgressScreen` | Saved activity results, per-topic mastery breakdown, and chronological practice history. |

### Secondary / Detail Routes (pushed from tabs)

- `TopicDetailScreen`: Simple explanation, key usage rules, everyday dialogue examples, and a direct button to start practice for that topic.
- `ActivitySessionScreen`: Focused, distraction-free activity view supporting both interactive pronoun questions (with instant explanation feedback) and guided practice recording (writing/practicing an everyday sentence + confidence rating), ending with a saved result summary.

---

## 3. Data Model & Offline-First Persistence

Proniva runs **100% offline-first** with no login required:

- **Curated Local Content (`lib/data/pronoun_topics_data.dart`):** Topics, explanations, usage examples, and practice questions are bundled directly in Dart for instant startup on Android and Web.
- **Core Models (`lib/models/`):**
  - `PronounTopic`: `id`, `title`, `subtitle`, `category`, `explanation`, `keyRules` (`List<String>`), `examples` (`List<UsageExample>`), `questions` (`List<PracticeQuestion>`).
  - `UsageExample`: `situation`, `sentence`, `highlightedPronoun`, `tip`.
  - `PracticeQuestion`: `id`, `topicId`, `prompt`, `options` (`List<String>`), `correctIndex`, `explanation`.
  - `PracticeAttempt`: `id`, `topicId`, `topicTitle`, `mode` (`quiz` | `guidedPractice`), `score`, `totalQuestions`, `confidenceRating` (`1`–`5`), `practiceNote` (user-entered sentence/reflection), `completedAt` (ISO-8601 string).
  - `AppSettings`: `themeMode` (`system` | `light` | `dark`), `largeTextEnabled` (`bool`).
- **Local Storage (`lib/services/storage_service.dart`):**
  - Uses `shared_preferences` to persist JSON-encoded `PracticeAttempt` history (`proniva_attempts_v1`) and `AppSettings` (`proniva_settings_v1`).
  - Abstracted behind a storage interface so unit and widget tests can run deterministically with mock/in-memory storage.

---

## 4. Theme & `lib/` File Structure

### Theme (`lib/theme/app_theme.dart`)

- **Material 3** (`useMaterial3: true`) with both **Light** and **Dark** `ThemeData`.
- Accessible, calm educational palette seeded from deep slate-blue (`#2B6CB0`) with distinct semantic colors for correct feedback, gentle hints, and errors.
- Generous spacing, minimum `48dp` touch targets, readable typography, semantic labels, and an optional Large Text toggle in settings.

### Folder-by-Folder `lib/` Structure

```text
Source-Code/lib/
├── main.dart                          # Entry point, storage initialization, ChangeNotifier root
├── app.dart                           # MaterialApp with Material 3 light/dark themes and AppShell
├── theme/
│   └── app_theme.dart                 # Light & dark ThemeData, color tokens, text styles
├── models/
│   ├── app_settings.dart              # Theme mode and accessibility settings model
│   ├── practice_attempt.dart          # Saved quiz/practice session attempt model (JSON)
│   └── pronoun_topic.dart             # PronounTopic, UsageExample, PracticeQuestion models
├── data/
│   └── pronoun_topics_data.dart       # Everyday pronoun curriculum (6 core topics + questions)
├── services/
│   └── storage_service.dart           # Offline-first SharedPreferences persistence wrapper
├── state/
│   └── app_state.dart                 # Central ChangeNotifier managing tabs, attempts, settings
├── screens/
│   ├── app_shell.dart                 # Scaffold with 4-tab NavigationBar & quick settings action
│   ├── home_screen.dart               # Overview dashboard, quick-start cards, recent snapshot
│   ├── learn_screen.dart              # Topic list with search and category filter chips
│   ├── topic_detail_screen.dart       # Plain-language rules, everyday examples, start CTA
│   ├── practice_screen.dart           # Topic selector + Quiz vs Guided Practice launcher
│   ├── activity_session_screen.dart   # Interactive questions / practice recording + result view
│   └── progress_screen.dart           # Mastery bars, saved results list, reset confirmation
└── widgets/
    ├── feedback_banner.dart           # Accessible immediate-feedback card for quiz answers
    ├── stat_summary_card.dart         # Metric card used on Home and Progress screens
    └── topic_card.dart                # Reusable topic card with category chip & mastery badge
```

---

## 5. Milestones (M1 – M6) & Screenshots

| Milestone | Scope & Deliverables | Screenshot |
|---|---|---|
| **M1** | Material 3 light/dark theme (`app_theme.dart`), `AppState` bootstrap, `AppShell` with 4-tab `NavigationBar`, and initial `HomeScreen` layout. | `assets/screenshots/01-home-dashboard.png` |
| **M2** | `PronounTopic` / `UsageExample` models, everyday topics seed data, `LearnScreen` with search/category filtering, and `TopicDetailScreen` with rules & examples. | `assets/screenshots/02-learn-topics.png` |
| **M3** | `PracticeQuestion` model, `PracticeScreen` topic & mode picker, and `ActivitySessionScreen` interactive quiz with instant feedback and score summary. | `assets/screenshots/03-practice-activity.png` |
| **M4** | `PracticeAttempt` model, `StorageService` (`shared_preferences`) persistence, and Guided Practice recording flow (everyday sentence input + confidence rating). | `assets/screenshots/04-record-practice.png` |
| **M5** | `ProgressScreen` with saved results history, per-topic mastery percentages, reset/clear dialog, and live stats synced onto `HomeScreen`. | `assets/screenshots/05-progress-results.png` |
| **M6** | `AppSettings` light/dark theme & large-text accessibility toggle, semantic labels, UI polish, and complete unit + widget test coverage. | `assets/screenshots/06-dark-theme-accessible.png` |

---

## 6. Verification Per Milestone

After each milestone `M1`–`M6` in `Source-Code/`:
1. Run `flutter analyze` and confirm **0 errors/warnings**.
2. Run `flutter test` and confirm **all tests pass** (covering models, storage/state logic, and key widget flows).
3. Launch `flutter run -d chrome --web-port=8080`, verify the new working state interactively, and capture the milestone screenshot into `assets/screenshots/NN-short-name.png`.
4. Commit via the two-commit progression workflow (`<primary commit>` + `docs(changelog): record progression for <hash>`) and push to `origin`.

---

## 7. Risks & Open Questions

1. **Missing CLI Tools on Machine (from Step 1 Audit):** `flutter`, `adb`, and a runnable `python` (`WindowsApps` alias failed) are not currently available on `PATH`. Flutter SDK must be installed and added to `PATH` before Step 3 (`flutter create`), Step 4 (`analyze`, `test`, `run`), and Step 5 (`build apk` / `appbundle`).
2. **Nested Repository Layout:** The template repo lives inside `test application/` (tracking `Common-Template.git` on `main`), while the parent `mobile-application/` directory has an empty `master` repo. All Proniva work and commits will target `test application/` unless instructed otherwise.
3. **Practice Recording Scope:** "Record pronoun practice" is planned as structured offline session recording (everyday sentence practice entry, topic quiz answers, and confidence self-rating) rather than raw microphone audio capture, ensuring reliable cross-platform Android + Web behavior without runtime permission friction. Confirm if voice/audio recording is needed instead.
4. **Git Remote Target:** `test application/` currently has `origin` set to `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`. Confirm before Step 3 push whether to keep this remote or point `origin` to your Proniva repository.
