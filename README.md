# StudyMate

StudyMate is a Flutter notes app for keeping class notes, ideas, and reminders
organized by subject. Notes and custom subjects are stored locally in SQLite;
the light/dark theme preference is saved with SharedPreferences.

## Run

```shell
flutter pub get
flutter run
```

The app is designed for Android and can also run on other platforms supported
by the installed Flutter SDK. SQLite requires a platform supported by `sqflite`.

## Verify

```shell
flutter analyze
flutter test
```

## Project structure

```text
lib/
  database/       SQLite schema and CRUD operations
  models/         Note and subject data models
  providers/      Notes and theme state
  screens/        Home, note editor, note details, and settings
  services/       Repository and theme preference interfaces
  utils/          Shared Material 3 theme
  widgets/        Reusable note cards, empty states, and subject dialog
  main.dart       App entry point and dependency setup
```

