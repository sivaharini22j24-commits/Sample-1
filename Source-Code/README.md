# Skill Prerequisite Map

A Flutter app (Material 3, Riverpod 3, SQLite via `sqflite`, `go_router`, and `graphview`) where learners add skills, link prerequisites safely, visualize dependencies, follow an ordered learning path, and track mastery progress.

## Features Included
- **Onboarding** (3 slides with persistent SQLite completion flag + choice to load the 12-skill Flutter sample roadmap or start empty)
- **Bottom Navigation** (`Home`, `Skills`, `Map`, `Progress`) with stateful branch preservation
- **SQLite Relational Schema** (`skills`, many-to-many `prerequisites` with `ON DELETE CASCADE`, `CHECK` constraints, and `app_meta`)
- **Pure-Dart Graph Engine** (`GraphValidator` DFS cycle & self-link detection with readable cycle paths, `TopologicalSorter` Kahn's algorithm for full/target learning orders, `LockedSkillGuidance` direct vs indirect missing analysis)
- **Optimistic Understood Toggles** with instant cross-tab progress updates, newly-unlocked announcements, and Undo
- **Interactive DAG Map** (`graphview` Sugiyama layout, arrows from foundation -> advanced, animated zoom/pan controls, double-tap zoom, orientation toggle, status colors + icons)
- **Skills Browser** (live search, status/category/difficulty filters, 7 sort modes, duplicate-safe Add/Edit form sheet)
- **Skill Detail Screen** (description, prerequisites, unlocks, locked-skill warning with study-first suggestion, searchable multi-select prerequisite sheet, cascade delete confirmation)
- **Learning Path Screen** (numbered vertical timeline, target-skill filter, hide-understood toggle)
- **Progress Screen** (animated overall ring, category & difficulty completion bars)
- **Unit & Widget Tests** (`graph_validator_test`, `topological_sorter_test`, `skill_status_test`, `skill_form_sheet_test`)

## Important Note on `sqflite`
`sqflite` provides **local (on-device) SQLite storage**, not online/cloud sync. To add cloud sync later, implement `SkillGraphRepository` against a remote backend (e.g., Supabase or Firebase) and sync with SQLite as the local cache.

## Setup & Run
Because Flutter is required to generate platform runner folders (`android/`, `ios/`) and resolve dependencies:

```powershell
cd skill_prerequisite_map
flutter create --platforms=android,ios .
flutter pub get
flutter analyze
flutter test
flutter run
```

> If your installed Flutter/Dart SDK is older than Dart 3.12 / Flutter 3.44, run:
> ```powershell
> flutter pub add flutter_riverpod sqflite path go_router uuid graphview
> ```
> to resolve compatible versions automatically.

## App Icon & Splash Screen
Add `flutter_launcher_icons: ^0.14.4` and `flutter_native_splash: ^2.4.8` to `dev_dependencies`, provide your PNG assets under `assets/icon/` and `assets/splash/`, then run:

```powershell
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Release APK
1. Generate a keystore with `keytool`.
2. Add `android/key.properties` (already ignored by `.gitignore`).
3. Configure `signingConfigs.release` in `android/app/build.gradle.kts`.
4. Build:
```powershell
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`.
