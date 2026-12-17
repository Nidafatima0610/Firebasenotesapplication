<div align="center">

# NoteFlow – Firebase Notes Application

**Your Notes. Your Space. Always in Sync.**

A modern, cross-platform notes application built with **Flutter**, **Material 3**, **Riverpod**, **GoRouter**, **Firebase Authentication**, and **Cloud Firestore**.

[![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.13.1-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-DD2C00?style=flat-square&logo=firebase&logoColor=white)](https://firebase.google.com)
[![Riverpod](https://img.shields.io/badge/State-Riverpod%20%5E3.5.0-4F46E5?style=flat-square)](https://riverpod.dev)
[![GoRouter](https://img.shields.io/badge/Routing-GoRouter%20%5E18.2.1-6D28D9?style=flat-square)](https://pub.dev/packages/go_router)

[Features](#key-features) • [Screenshots](#app-screenshots) • [Firebase Architecture](#firebase-integration) • [Setup](#installation--setup) • [Demo Video](#demo-video) • [Documentation](#project-documentation)

</div>

---

## Overview

**NoteFlow** provides each authenticated user with a private, real-time cloud notes workspace powered by Firebase. Designed with clean feature-first separation and responsive Material 3 components, NoteFlow supports complete authentication flows, one-time starter note onboarding for new users, instant client-side search, category filtering, profile management, and persisted Light/Dark themes.

---

## App Screenshots

All screenshots below were captured from the live Android application running on real hardware.

### Authentication Flow

<table>
  <tr>
    <td align="center" width="33%">
      <img src="screenshots/01_login.png" alt="Login Screen" width="220" />
      <br />
      <strong>Login Screen</strong>
      <br />
      <sub>Email/password sign-in, password visibility toggle, and reset link access.</sub>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/02_register.png" alt="Register Screen" width="220" />
      <br />
      <strong>Register Screen</strong>
      <br />
      <sub>Full name, email, password, and confirmation validation via Firebase Auth.</sub>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/03_forgot_password.png" alt="Forgot Password Screen" width="220" />
      <br />
      <strong>Forgot Password Screen</strong>
      <br />
      <sub>Dispatches Firebase password reset emails with clear status feedback.</sub>
    </td>
  </tr>
</table>

### Home Dashboard & Note Editor

<table>
  <tr>
    <td align="center" width="33%">
      <img src="screenshots/04_home_starter_notes.png" alt="Home Screen with Starter Notes" width="220" />
      <br />
      <strong>Home & Starter Notes</strong>
      <br />
      <sub>Personalized greeting, note count, search bar, category chips, and 3 starter notes.</sub>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/05_add_note.png" alt="Add Note Screen" width="220" />
      <br />
      <strong>Add Note Screen</strong>
      <br />
      <sub>Category selection, title & content validation, and optional image URL attachment.</sub>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/06_notes_list.png" alt="Notes List Dashboard" width="220" />
      <br />
      <strong>Notes List</strong>
      <br />
      <sub>Real-time Firestore sync displaying recent notes and full notes list.</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="screenshots/07_edit_note.png" alt="Edit Note Screen" width="220" />
      <br />
      <strong>Edit Note Screen</strong>
      <br />
      <sub>Update category, title, content, or image URL, plus top-bar delete confirmation.</sub>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/08_profile.png" alt="Profile Screen" width="220" />
      <br />
      <strong>Profile Screen</strong>
      <br />
      <sub>Displays user metadata, sync status, and inline display name updates.</sub>
    </td>
    <td align="center" width="33%">
      <img src="screenshots/09_settings.png" alt="Settings Screen" width="220" />
      <br />
      <strong>Settings Screen</strong>
      <br />
      <sub>System/Light/Dark theme switcher, dashboard layout toggle, About, and Help.</sub>
    </td>
  </tr>
</table>

### Dark Mode

<table>
  <tr>
    <td align="center">
      <img src="screenshots/10_home_dark_mode.png" alt="Home Screen in Dark Mode" width="240" />
      <br />
      <strong>Dark Mode Dashboard</strong>
      <br />
      <sub>Consistent Material 3 dark surfaces, typography contrast, category chips, and cards persisted locally.</sub>
    </td>
  </tr>
</table>

---

## Key Features

| Area | Capabilities |
| :--- | :--- |
| **Authentication** | Splash screen, onboarding flow, registration, login with password visibility toggle, forgot password recovery emails, session persistence, and logout confirmation dialog via Firebase Authentication. |
| **Notes Management (CRUD)** | Create, view, edit, and delete notes with title, rich multi-line content, category selection (`Personal`, `Work`, `Study`, `Ideas`, `Important`, `Other`), optional image URL, created/updated timestamps, and local draft preservation. |
| **Real-Time Firestore Sync** | Stream-based updates synced to Cloud Firestore with loading, empty, and retryable error states. |
| **Search & Filtering** | Instant live search across note titles and content, category filter pills, and list/grid layout switching. |
| **Starter Notes Onboarding** | Automatically seeds 3 private, editable, and deletable starter notes (`Welcome to NoteFlow`, `My Daily Goals`, `My Ideas`) once on a new user's first login without recreating deleted notes. |
| **Profile & Settings** | View account details, update display name, toggle dashboard grid/list layout, access About & Help screens, and switch between System, Light, and Dark modes persisted with `SharedPreferences`. |
| **Responsive Material 3 UI** | Indigo/violet palette, keyboard-safe forms, subtle elevation, confirmation dialogs, and adaptive layouts across small and large viewports. |

---

## Technologies Used

| Category | Technology / Package | Version (`pubspec.yaml`) | Purpose |
| :--- | :--- | :--- | :--- |
| **Framework & SDK** | Flutter & Dart | `^3.13.1` | Cross-platform UI and Material 3 design system |
| **Authentication** | `firebase_auth` | `^7.2.0` | User sign-up, sign-in, password reset, and profile updates |
| **Cloud Database** | `cloud_firestore` | `^7.3.0` | Real-time per-user cloud storage for notes and user flags |
| **Firebase Core** | `firebase_core` | `^5.3.0` | Firebase initialization across supported platforms |
| **State Management** | `flutter_riverpod` | `^3.5.0` | Reactive controllers, dependency injection, and auth-gated streams |
| **Navigation** | `go_router` | `^18.2.1` | Declarative routing and authentication/onboarding guards |
| **Local Storage** | `shared_preferences` | `^2.5.6` | Persisting theme mode, onboarding state, layout toggle, and note drafts |
| **Formatting** | `intl` | `^0.20.3` | Localized date and timestamp formatting |
| **UI & Quality** | `cupertino_icons`, `flutter_lints` | `^1.0.8`, `^6.0.0` | Platform icons and Dart static analysis rules |

---

## Firebase Integration

NoteFlow cleanly separates Firebase logic inside `lib/services/` and `lib/core/firebase/` and keeps every user's workspace strictly private:

- **Firebase Authentication:** Manages user accounts, persistent sessions, display name updates, and password reset emails while mapping auth exceptions to readable UI messages (`lib/core/errors/firebase_error_mapper.dart`).
- **User-Scoped Firestore Schema:**
  - `users/{userId}` — Stores per-user metadata including the `starterNotesSeeded` flag so the 3 starter notes are created only once per account.
  - `users/{userId}/notes/{noteId}` — Stores private note documents (`id`, `title`, `content`, `category`, `createdAt`, `updatedAt`, optional `imageUrl`, and `isStarter`).
- **Security Rules (`firestore.rules`):** Firestore security rules included in the project enforce `request.auth != null && request.auth.uid == userId` on both `users/{userId}` and `users/{userId}/notes/{noteId}`, preventing cross-user access and validating `title`, `content`, `category`, `imageUrl`, and `isStarter` types/bounds server-side. No secrets or private credentials are exposed in documentation or source explanations.

---

## Project Structure

```text
firebase_notes_application/
├── lib/
│   ├── core/
│   │   ├── constants/          # App constants & local storage keys
│   │   ├── errors/             # App exceptions & Firebase error mapper
│   │   ├── firebase/           # Safe Firebase initialization wrapper
│   │   └── utils/              # Responsive helpers & input validators
│   ├── features/
│   │   ├── auth/               # Auth controller, splash, onboarding, login, register, forgot password
│   │   ├── home/               # Main notes dashboard screen
│   │   ├── notes/              # Notes controller, note editor screen, cards, chips, dialogs
│   │   ├── profile/            # User profile & account details screen
│   │   └── settings/           # Settings, About NoteFlow, and Help & Support screens
│   ├── models/                 # AppUser, Note, NoteCategory, OnboardingItem, StarterNotes
│   ├── providers/              # Riverpod providers for Firebase, auth, notes, theme, preferences
│   ├── routing/                # GoRouter configuration, route names, auth refresh notifier
│   ├── services/               # AuthService, NotesFirestoreService, UserFirestoreService, LocalPreferencesService
│   ├── theme/                  # Material 3 light/dark themes, palette, and typography
│   ├── widgets/                # Shared buttons, inputs, banners, sync chip, dialogs
│   ├── app.dart                # Root MaterialApp.router configuration
│   ├── firebase_options.dart   # Generated FlutterFire options
│   └── main.dart               # App entry point & ProviderScope bootstrap
├── test/
│   ├── core/                   # Validator & Firebase error mapper unit tests
│   ├── features/               # Auth, Notes dashboard, Settings/Profile widget tests
│   ├── models/                 # AppUser, Note, NoteDraft, and StarterNotes unit tests
│   └── widget_test.dart        # Root app smoke test
├── screenshots/                # Live Android app screenshots (01–10)
├── recordings/                 # Walkthrough submission video
├── documentation/              # Complete PDF project report
├── firestore.rules             # User-isolated Cloud Firestore security rules
├── firebase.json               # Firebase project & rules configuration
└── pubspec.yaml                # Dependencies and SDK constraints
```

---

## Installation & Setup

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart `^3.13.1`)
- A Firebase project on the Spark (free) plan with **Email/Password Authentication** and **Cloud Firestore** enabled
- [Firebase CLI](https://firebase.google.com/docs/cli) & [FlutterFire CLI](https://firebase.flutter.dev/docs/cli)

### Steps

1. **Clone the repository**
   ```bash
   git clone <your-repository-url>
   cd firebase_notes_application
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure your own Firebase project**
   > Replace the placeholder Firebase setup with your own project credentials using FlutterFire CLI rather than committing private keys manually.
   ```bash
   firebase login
   flutterfire configure
   ```
   Ensure **Email/Password** sign-in is enabled in Firebase Authentication and deploy the included Firestore rules:
   ```bash
   firebase deploy --only firestore:rules
   ```

4. **Run the application**
   ```bash
   flutter run
   ```

### Android APK Build

No prebuilt `.apk` binary is committed to this repository. To build a release APK locally on a configured Flutter/Android environment, run:

```bash
flutter build apk --release
```

---

## Testing & Code Quality

Verified results on the current codebase:

- `flutter analyze` — **No issues found.**
- `flutter test` — **30 tests passed** (covering validators, error mapping, models, starter notes, authentication screens, notes CRUD/search/filtering/isolation, dark mode, responsive layout, and settings/profile flows using in-memory service fakes and mocked `SharedPreferences`).

---

## Demo Video

- [NoteFlow Submission Walkthrough Video (MP4)](recordings/NoteFlow_Submission_60sec.mp4)

---

## Project Documentation

- [NoteFlow – Firebase Notes Application Report (PDF)](documentation/NoteFlow_Project_Report.pdf)
