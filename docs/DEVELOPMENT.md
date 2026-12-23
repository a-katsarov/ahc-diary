# Developing AHC Diary

This is the guide for working on the code. The rules for contributions are in
[CONTRIBUTING.md](../CONTRIBUTING.md). The product description is in
[docs/prd](prd) and the interactive mock-up in [docs/mockup](mockup), both in
Bulgarian (the mock-up can be switched to English). Comments in the code are in
Bulgarian too.

## Building

You need Flutter 3.50.2. Android builds also need the Android SDK and NDK; iOS
builds need a Mac.

```sh
flutter pub get
dart run build_runner build
flutter run
```

For Android and iOS, SQLite3 Multiple Ciphers is compiled from
`third_party/sqlite3mc` (see [its README](../third_party/sqlite3mc/README.md)),
selected by `hooks:` in `pubspec.yaml`. Without it the database would not be
encrypted, and the app refuses to open it. Tests on your computer use the
precompiled library that the `sqlite3` package downloads and checks by SHA-256.

`lib/data/db/database.g.dart` and `lib/l10n/app_localizations*.dart` are
generated. Do not edit them by hand.

## Checks

```sh
python3 tool/license_headers.py --check
flutter analyze
flutter test --concurrency=2
```

A test run counts as successful only when it ends with `All tests passed!`.
Tests are heavy: on Linux, `tool/heavy.sh <command>` runs one under a memory and
time limit.

| What | Command |
|---|---|
| Translations | `flutter gen-l10n` |
| Kotlin tests of the quick entry queue | `cd android && ./gradlew :app:testDebugUnitTest --tests '*QuickRecordStoreTest'` |
| The iOS project, without a Mac | `python3 tool/check_xcode_project.py` |
| Screenshots of the screens, into `build/screenshots` | `flutter test --update-goldens tool/snimki_test.dart` |
| The pictures in the README | `flutter test tool/snimki_readme_test.dart`, then `tool/readme_images.sh` |

In screen tests use `pumpDiary` from `test/support/pump_app.dart` (an in-memory
database; "now" is 22 December 2026, 14:20 in Sofia) and `loadAppFonts` in
`setUpAll`. Use invented names, medicines and doses only.

## Structure

```
lib/
  main.dart     data folder, settings, licences, start
  app/          the app, routes, navigation, theme, language
  data/
    db/             tables, converters, key, opening
    repositories/   the only place with queries
    device/         reminders, lock, screen, error descriptions
    backup/         archive, merging, Excel, CSV
    video/          encrypted videos and photos
  domain/       no Flutter and no drift: models, time, rules
  features/     one folder per feature, with <feature>_routes.dart
  widgets/      shared components
```

Material comes from the `material_ui` package, not from
`package:flutter/material.dart`; do not mix the two.

## Data rules

- Screens read models from `domain/` and write through repositories. They do not
  write SQL.
- Deleting a record only marks it. Changes are kept in `record_changes`.
- Each person changes only their own record for a day or a dose; the other one
  stays.
- A patient imported in doctor mode is read-only, in the repositories as well.
- A profile is erased for good only through `childDeletionProvider`. Anything you
  keep outside the database for a profile needs its own line in
  `childDeletedHooksProvider`.
- Do not call `DateTime.now()` directly; use `clockProvider`. A `Moment` is UTC
  with the offset at the time of recording. Some days have 23 or 25 hours.
- A missing record is never shown or counted as "no episode" or "missed dose".
- The settings file is not encrypted: no names and no health data in it.

In the code and the database a profile is called `child`, for historical reasons.

## Database, schema and migrations

The database is `diary/diary.db` in the app's private folder, encrypted through
SQLite3 Multiple Ciphers. The key is in the Keystore or Keychain.
`resetOnError: false` must stay: by default the storage package deletes
everything after an error, and the records are lost together with the key.

The schema is in `drift_schemas/diary`, and `test/data/schema_test.dart` fails
when the tables no longer match it. **There is no release yet**, so the schema is
still version 1 and may be changed in place (delete `drift_schema_v1.json`
first). After the first release every change raises `schemaVersion` and comes
with a migration.

```sh
dart run build_runner build
dart run drift_dev make-migrations
dart run drift_dev schema generate drift_schemas/diary test/drift/diary/generated
```

Changes to the archive format or to stored values must keep older backups
readable.

## Texts and translations

All visible text is in `lib/l10n`: `app_en.arb` (the main one) and `app_bg.arb`.
Keys start with a feature prefix (`today`, `episode`, `treatment`, ...); a test
checks this. Enum labels are in `lib/app/labels.dart`.

In the home diary say "profile" only for actions on the record, otherwise use the
name or no noun at all; in doctor mode say "patient". Do not assume that the
person is a child. Nothing on the lock screen, in widgets or in notifications
names the person or adds health details; only the app name itself shows.

### Frozen words

Some translated words are stored **as text** in the database and in backups:
dose units, weekday names, field names in the treatment history, and ready
answers. The app recognises them in both languages.

- Never just change or delete such a word. Keep the old text as a known former
  text: `lib/features/treatment/stored_text.dart` and
  `lib/features/details/ready_answers.dart`.
- `test/features/treatment/stored_text_test.dart` lists every frozen word. Add
  to it; do not remove from it.

## Device code

- Reminders reschedule themselves (`lib/data/device/reminder_controller.dart`).
  Notification texts carry no name and no diagnosis, and a medicine name only if
  the user allowed it.
- The quick entry button and widgets never get the database key. They write
  small files to a queue that the app reads later.
- A new permission or a new file outside the database must be described in
  `lib/features/settings/privacy_page.dart`, `PRIVACY.md` and `PRIVACY.bg.md`.
- **The iOS code has never been built.** A first build on a Mac has to check the
  build itself, the widget and control, notification actions, backup exclusion,
  opening a backup from another app, Face ID and screenshot blocking.

## Dependencies

A new package, font, list or image needs a licence compatible with GPL 3 (for
fonts also the OFL). Add the licence text to `assets/licenses` and register it.
No Google Play services, Firebase, closed libraries or packages that download
precompiled binaries for the phone builds.

## Releases

There is no release yet. `tool/release.sh` builds the Android APKs from a clean
copy without network access and checks them with `tool/check_release.py`
(permissions, licences, personal data); Linux only. `tool/proba_release.sh` tries
an APK in its own emulator. Before a first release:

- a publisher, the missing fields in both privacy policies, and a public address
  for the policy;
- a release signing key (the build currently uses the debug key);
- registering the application identifier `org.ahcbg.diary` and its App Group
  with Apple; it must not change after the first release;
- tests on real phones;
- legal review of the texts and review of the medical wording by a child
  neurologist.
