# Skill Prerequisite Map

A Flutter app for learning the right skill in the right order. Create a personal
skill map, connect prerequisite topics, mark what you understand, and follow a
recommended sequence toward your goal.

## What you can do

- Add, search, edit, and delete skills with a description, category, and
  difficulty.
- Connect prerequisite topics to each skill. Self-links and circular
  dependencies are prevented.
- Explore the interactive dependency map and open any topic for its details.
- Mark available skills as understood. Completing a prerequisite unlocks the
  next topic.
- Follow the full learning sequence or the prerequisite path for one selected
  goal.
- Track overall progress and completion by category and difficulty.
- Get a next-skill recommendation based on prerequisite order.
- Open a prefilled WhatsApp message to a mentor. Enter the mentor's number with
  its country code when prompted; the number is not saved by the app.
- Load a sample Flutter roadmap to explore the app before adding your own
  skills.

## Storage and privacy

Skills, prerequisite links, and onboarding state are stored in a local SQLite
database on the device. The app does not currently sync data between devices or
send learning progress to a server. WhatsApp opens only after you enter a
mentor's phone number.

## Run the app

From this directory:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

## Architecture

- **UI:** Flutter Material 3, with Riverpod state management and `go_router`
  navigation.
- **Domain:** A prerequisite graph with cycle validation and deterministic
  topological ordering.
- **Persistence:** SQLite through `sqflite`, behind the
  `SkillGraphRepository` interface.
- **Map:** The `graphview` Sugiyama layout presents prerequisite edges from
  foundations to dependent skills.
