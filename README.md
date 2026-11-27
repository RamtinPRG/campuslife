# CampusLife

CampusLife is an offline Android app for the Sharif Mobile Programming UI assignment. It opens in Persian with sample data. The five main tabs cover the dashboard, timetable, courses, calendar, and profile.

## Run with Flutter 3.50.1

Install Flutter 3.50.1, a JDK supported by Gradle 9.5, Android SDK platforms 35 and 36, and NDK 28.2.13676358, and CMake 3.22.1. The Gradle wrapper is included.

```sh
flutter --version
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```

The release build is signed with the local Android debug key so it can be installed for grading. The universal APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

The launcher label is `403105782`. The Android application ID is `ir.sharif.mp.s403105782`. AAPT2 rejects the assignment's all-numeric final segment in `ir.sharif.mp.403105782`. If the course gives a different valid prefix, the application ID can be overridden with the `campusApplicationId` Gradle project property.

## Implementation

- `lib/main.dart` is the entry point. `lib/app/` starts the store, configures locale and theme, and wires the main tabs.
- `lib/features/` contains screens and workflows grouped by feature. Start with the relevant page when changing a screen. The entry editor keeps form fields and saving logic in separate files within the same Dart library.
- `lib/shared/` contains reusable widgets, design tokens and formatting helpers.
- `lib/data/` contains the typed entry model and Riverpod store. Drift saves entries and settings in SQLite transactions. The entry table uses parent IDs and cascading deletion for semesters, courses, projects, and their children. Academic checklists and extension history are embedded with their owner entries. The database uses a compact schema adapted from the proposed schema.
- `android/app/src/main/` handles local notifications, the Android document picker, and PIN or biometric unlock. Enable OS notifications in Profile → Reminder settings to receive alerts. Android can defer inexact alarms on newer devices. PIN protects cold launches and is excluded from JSON exports. Biometric unlock depends on OS support and enrollment and uses the PIN as a fallback.
- `test/campuslife_test.dart` covers date extensions, SQLite persistence, semester isolation, backup validation, course deletion, navigation, RTL/LTR, dark mode on a narrow viewport, and event entry.

Dates are persisted as ISO-8601 UTC timestamps. Persian screens display Jalali dates and English screens display Gregorian dates. The original assignment deadline stays with the record. Each extension adds a timestamp and an optional reason. After an activity is completed, the app cancels its pending reminder. JSON backup files contain academic data and preferences and can be restored from the profile screen.

## Design notes

The course Figcraft file supplied the screen hierarchy, color tokens, card styles, navigation order, and sample content. The app uses Inter for English and B Nazanin for Persian, matching Figcraft. The approved screens provide the visual reference for supporting forms. The app delegates the status bar to Android, adds controls for creating records, and gives the monthly calendar a complete grid of real dates. Seed dates are relative to first launch so the example classes and deadlines are immediately available.

The bottom navigation, search fields, academic activities, timetable, calendar, profile, security, and selected action buttons use artwork extracted from the Figcraft vector paths. The outline assets in `assets/figcraft/` inherit the app theme colors through `FigcraftIcon`.
The CampusLife design and logo come from the [Sharif course repository](https://github.com/sahrif-mp-ir/14051-HW2) under CC BY-NC 4.0. The logo was resized for Android launcher and splash resources. The logo license and font licenses are included under `assets/`.

The bundled B Nazanin files come from [css-persian (regular)](https://github.com/intuxicated/css-persian/blob/master/fonts/BNazanin.ttf) and [WFonts (bold)](https://www.wfonts.com/font/b-nazanin). No separate redistribution license was verified.
