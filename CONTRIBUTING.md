# Contributing to AHC Diary

Thank you for helping. The project is at <https://github.com/a-katsarov/ahc-diary>. The app is used to write about the health of real people, many of them children, so a few
rules are strict.

## License

AHC Diary is licensed under the GNU General Public License, version 3 or
later ([LICENSE](LICENSE)), with an additional permission for application stores
([LICENSE-EXCEPTIONS.md](LICENSE-EXCEPTIONS.md)). Unless you state otherwise,
your contribution is submitted under the same terms, including that permission.
Only submit work that you have the right to license this way. No rights to the
names or logos of any organisation are granted.

You may add yourself to [AUTHORS](AUTHORS).

## No real health data

Never put real health data, a person's name, photos or videos in an issue, a test,
a screenshot or a commit. Invent your examples. Security problems are reported as
described in [SECURITY.md](SECURITY.md).

## Checks

You need Flutter 3.50.2. See the [README](README.md) for building.

```sh
flutter pub get
dart run build_runner build
python3 tool/license_headers.py --check
flutter analyze
flutter test --concurrency=2
```

- A change to the iOS project also passes
  `python3 tool/check_xcode_project.py`; a change to the quick entry queue on
  Android also passes its Kotlin tests (see
  [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)).
- New source files start with the license notice;
  `python3 tool/license_headers.py` adds it.
- A change in behaviour comes with a test.
- The structure of the code and the rules for data, the database and the frozen
  words are in [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).
- A change that touches data, permissions or files outside the database also updates
  [PRIVACY.md](PRIVACY.md), [PRIVACY.bg.md](PRIVACY.bg.md) and the privacy screen
  in the app.
- A new dependency must be free software and must not add network access,
  analytics or advertising.

## Texts and translations

Text shown to users belongs in `lib/l10n`: `app_en.arb` (the main one) and
`app_bg.arb`, with the same keys. Store texts are in `fastlane/metadata`.

- Say "record", "view", "share". Avoid words that claim the app monitors,
  detects, predicts, improves or treats anything.
- Use British spelling in English. In Bulgarian, address the reader as „Вие“.
- A translation says the same as the original.

To propose another language, write to diary@ahcbg.org first: the app currently
offers only English and Bulgarian, and adding one needs code changes too.

## What the project deliberately does not do

- No server, account, cloud synchronisation, advertising, analytics or automatic
  crash reporting.
- No internet permission in the released Android app.
- No diagnosis, no detecting or predicting episodes, no alerts based on the data.
- No judgement of whether a medicine works, no trend lines or "good/bad" ratings.
- No calculating or suggesting doses, and no built-in medicine or dose values for
  anyone.
- No name or diagnosis in notifications, under the app icon or in file names.
- A missing record is never shown or counted as "no episode" or "missed dose".

Proposals that need any of these will not be accepted.
