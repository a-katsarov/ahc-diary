<p align="center">
  <img src="docs/images/icon.webp" width="128" height="128" alt="The AHC Diary icon: a white notebook with a coral bookmark ribbon on a dark blue background">
</p>

<h1 align="center">AHC Diary</h1>

<p align="center">An offline diary for people with alternating hemiplegia of childhood (AHC) and their families.<br>
  Note an episode when it happens, and show the doctor a clear account later.</p>

<p align="center">
  <a href="#license"><img src="https://img.shields.io/badge/license-GPL--3.0--or--later-informational?style=flat" alt="License: GPL-3.0-or-later"></a>
  <a href="#status"><img src="https://img.shields.io/badge/platforms-Android%20%7C%20iOS-informational?style=flat" alt="Platforms: Android, iOS"></a>
  <a href="#building"><img src="https://img.shields.io/badge/built%20with-Flutter-informational?style=flat" alt="Built with Flutter"></a>
  <a href="#languages"><img src="https://img.shields.io/badge/languages-English%20%7C%20%D0%91%D1%8A%D0%BB%D0%B3%D0%B0%D1%80%D1%81%D0%BA%D0%B8-informational?style=flat" alt="Languages: English, Bulgarian"></a>
  <a href="#status"><img src="https://img.shields.io/badge/status-in%20development-orange?style=flat" alt="Status: in development"></a>
</p>

<p align="center">
  <a href="#features"><b>Features</b></a> ·
  <a href="PRIVACY.md"><b>Privacy</b></a> ·
  <a href="#building">Building</a> ·
  <a href="#на-български">Български</a>
</p>

![Three screens of the app: the day so far, an episode being timed, and the calendar of the last weeks](docs/images/app-overview.webp)

> **An early version.** There is no release yet, trying it on a real phone has only just begun, and the iPhone
> version has never been built. It is not a medical device.

AHC is a rare neurological condition with recurring episodes of paralysis or dystonia and, in some people, epileptic
seizures. At each appointment the person or their family is asked again what happened, when, and what was going on
before it. This diary is for writing that down at the time.

## An episode in one tap

One tap starts the record and its clock. The type, the affected parts of the body, how severe it was and what was
given can be added while it lasts or afterwards, and a past episode can be added too. Weakness or stiffness that lasts
all day is recorded separately from episodes, so the two are never added together.

## Your data stays on your phone

There is no account, server, advertising, analytics or automatic crash report, and the released Android app has no
internet permission. The database, videos and photos are encrypted; a few files with settings and technical data are
not. Data leaves the phone only when you save, print, share or send it yourself. PDF, Excel and CSV files are not
encrypted. The [privacy policy](PRIVACY.md) ([Български](PRIVACY.bg.md)) says exactly what is kept and where.

## Features

- **A guided start.** Step by step through the profile, regular medicines, reminders and the emergency card. Only the
  profile is required; the rest can be skipped and finished later.
- **Episodes.** Start one with a tap or add a past one, with type, body parts and the help given. If the severity
  changes while it lasts, each change is kept with its time.
- **The day as a whole.** Weakness or stiffness, sleep, mood, walking, speech, eating and factors you choose.
- **Treatment.** Medicines, supplements, diet, CBD, oxygen and rescue medicines from the doctor's plan, each dose as
  given or missed, and a history of changes. A dose nobody marked stays “no record”. Every name and amount is typed by you; the app has none of its own.
- **More detail, when wanted.** Videos of episodes, photos of medicine packages, symptoms, measurements, skills,
  tests, procedures and doctor visits. These fields are hidden until you turn them on.
- **For the doctor.** A calendar, a timeline and a report to print or save as PDF.
- **Emergency card.** What you entered about the diagnosis, risks, treatment and contacts, in English or Bulgarian.
- **Backups and export.** Password-encrypted backups that can be merged with the diary on another phone, for example
  a family member's; export to Excel and CSV.
- **Doctor mode.** A doctor imports a patient's backup and can only read it.
- **Reminders.** For the daily entry, medicines and backups, if you turn them on.
- **App lock.** Fingerprint, face or phone code, or a PIN on a phone without a screen lock.
- **Quick entry.** A button and a widget for noting the start of an episode without opening the app. Still being
  tested.
- **Several profiles** in one diary.

<table>
  <tr>
    <td width="33%"><img src="docs/images/treatment.webp" alt="The treatment screen with a rescue medicine, an ongoing medicine and a supplement, all made up"></td>
    <td width="33%"><img src="docs/images/report.webp" alt="The report for the doctor, with the period, the number of filled days and the time in episodes"></td>
    <td width="33%"><img src="docs/images/emergency.webp" alt="The emergency card with a call button, the diagnosis, the date of birth and the genetic variant"></td>
  </tr>
  <tr>
    <td>Treatment, as the family entered it</td>
    <td>The report for the doctor</td>
    <td>The emergency card</td>
  </tr>
</table>

The pictures are of the app itself, with made-up data.

## Status

AHC Diary is in development.

- There is **no release**, so there is nothing to install. It can be built from the source.
- It is checked by automated tests and, in part, in an Android emulator. Trying it
  on a **real phone has only just begun**.
- The **iPhone version has never been built**.
- The medical wording has not been reviewed by a neurologist, and the privacy texts have not been reviewed by a
  lawyer.

Do not rely on it yet as the only record of anything.

## What it is not

AHC Diary records and shows what you enter. It is **not a medical device**: it does not diagnose, detect or predict
episodes, calculate doses or judge whether a treatment works, and it does not replace the doctor. In an emergency,
follow your doctor's plan and call 112 or your local emergency number.

## На български

„AHC дневник“ е офлайн дневник за хора с алтернираща хемиплегия и близките им, на всяка възраст. С едно
докосване записвате пристъп, отбелязвате как е минал денят и какво е дадено, а после показвате на лекаря календар
и отчет. Дневникът остава на телефона Ви: няма акаунт, сървър, реклами и статистика. Приложението е на български и
английски.

Това е **ранна версия**: още няма издание, пробата на истински телефон едва започва, а версията за iPhone не е сглобявана.
Приложението **не е медицинско изделие** и не замества лекаря. При спешен случай следвайте плана от лекаря и се
обадете на 112. Вижте [политиката за поверителност](PRIVACY.bg.md).

## The repository

| | |
|---|---|
| `lib/` | the app (Flutter): data, rules and screens |
| `android/`, `ios/` | the parts for each system: quick entry, reminders, opening a backup |
| `test/` | the automated tests |
| `third_party/` | the source of SQLite3 Multiple Ciphers |
| `assets/`, `drift_schemas/` | fonts, licence texts, word lists for passwords; the database schema |
| `tool/` | build, check and screenshot scripts |
| `docs/` | [developing](docs/DEVELOPMENT.md), the product description and the mock-up (in Bulgarian) |
| `fastlane/` | texts for the app stores |

## Building

You need Flutter 3.50.2.

```sh
flutter pub get
dart run build_runner build
flutter run
```

How the code is organised, how to test it and what must not be changed lightly is in
[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md), and report vulnerabilities as described in [SECURITY.md](SECURITY.md), not in a
public issue. Never put real health data, names, photos or videos of a real person in an issue, a test or a
screenshot. The source is at <https://github.com/a-katsarov/ahc-diary>.

## Languages

The app is in English and Bulgarian. It starts in English; the language is chosen on the first screen or in Settings.

## License

Copyright (C) 2026 The AHC Diary authors (see [AUTHORS](AUTHORS))

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public
License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later
version. It comes WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
PARTICULAR PURPOSE.

The full text is in [LICENSE](LICENSE). [LICENSE-EXCEPTIONS.md](LICENSE-EXCEPTIONS.md) adds a permission for
application stores and covers names and trademarks. This project is not made or endorsed by any organisation.

The Raleway and Source Sans Pro fonts are under the SIL Open Font License 1.1, and SQLite3 Multiple Ciphers is under
the MIT License; their texts are in [assets/licenses](assets/licenses). Other packages keep their own licenses, which
the app lists under More → Licences.

The word lists for suggested backup passwords (`assets/backup/words_bg.txt` and `words_en.txt`) were written for this
project with an AI assistant, theme by theme. They are not taken from EFF, BIP-39, Diceware or another published
list; a system dictionary was used only to check the Bulgarian spelling. They are under the same license as the app.
