<div align="center">

<img src="assets/icon.png" width="96" alt="VocabHub logo">

# VocabHub

**A community-driven vocabulary app with 800+ curated GRE words.**

[![Get it on Google Play](https://img.shields.io/badge/Google_Play-Download-34A853?logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=com.vocabhub.app)
[![Try on the web](https://img.shields.io/badge/Web-vocabhub.web.app-2E7D5B?logo=firebase&logoColor=white)](https://vocabhub.web.app/)
[![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/maheshj01/vocabhub?style=social)](https://github.com/maheshj01/vocabhub/stargazers)

[Features](#features) •
[Screenshots](#screenshots) •
[Getting started](#getting-started) •
[Contributing](#contributing) •
[License](#license)

</div>

---

## About

VocabHub helps you build your English vocabulary, whether you're preparing for
the GRE or just want to learn new words. Each word comes with its meaning,
synonyms, example sentences and mnemonics. You can track what you've mastered
and discover a new word every day.

The word list is open and crowd-sourced. Anyone can suggest edits, add
examples or propose new words, and every change is visible to everyone.

## Features

- **800+ curated GRE words** with meanings, synonyms, examples and mnemonics
- **Word of the Day**, shown in the app and as a **home screen widget** on
  Android and iOS (including an iOS lock screen widget)
- **Smart search** that finds a word by its meaning or synonyms, not just its spelling
- **Track your progress** by marking words as mastered or bookmarking them
- **Collections** for grouping words around your own interests
- **Explore** words one by one, with a hands-free mode that scrolls on its own
- **Community edits**: suggest changes to any word; all edits are public
- **Sign in** with Google or your phone number; browse without an account
- **Dark mode and themes**, plus offline support for learning on the go
- **Responsive layout** for phones, tablets, desktop and web

## Platforms

| Android | iOS | Web | macOS |
| :-----: | :-: | :-: | :---: |
|   ✅    | ✅  | ✅  |  ❌   |

<a href="https://play.google.com/store/apps/details?id=com.vocabhub.app" target="_blank"><img src="assets/googleplay.png" height="56" alt="Get it on Google Play"></a>
<a href="http://www.amazon.com/gp/mas/dl/android?p=com.vocabhub.app" target="_blank"><img src="assets/amazonappstore.png" height="56" alt="Available at Amazon Appstore"></a>

## Screenshots

| | | |
| :-: | :-: | :-: |
| <img src="screenshots/previews/preview%201.png" width="260"> | <img src="screenshots/previews/preview%202.png" width="260"> | <img src="screenshots/previews/preview%203.png" width="260"> |
| <img src="screenshots/previews/preview%204.png" width="260"> | <img src="screenshots/previews/preview%205.png" width="260"> | <img src="screenshots/previews/preview%206.png" width="260"> |

More screenshots are in [`screenshots/`](screenshots/).

## Tech stack

| Area | Tools |
| --- | --- |
| App | [Flutter](https://flutter.dev) and Dart, state with [Riverpod](https://riverpod.dev) |
| Backend and data | [Supabase](https://supabase.com) (Postgres) |
| Auth | Firebase Authentication (Google and phone sign-in) |
| Notifications and config | Firebase Cloud Messaging, Remote Config, Analytics |
| Home screen widgets | [`home_widget`](https://pub.dev/packages/home_widget), WidgetKit (iOS) and AppWidget (Android) |
| Updates and releases | [Shorebird](https://shorebird.dev) code push, Firebase Hosting for the web |

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) **3.47** (stable)
- Xcode (for iOS) and/or Android Studio (for Android)
- A [Firebase](https://console.firebase.google.com/) project
- A [Supabase](https://supabase.com/dashboard) project

### 1. Clone and install dependencies

```bash
git clone https://github.com/maheshj01/vocabhub.git
cd vocabhub
flutter pub get
```

### 2. Set up Firebase

Install the [Firebase CLI](https://firebase.google.com/docs/cli) and
[FlutterFire CLI](https://firebase.google.com/docs/flutter/setup), then run:

```bash
flutterfire configure
```

Move the generated `firebase_options.dart` to `lib/utils/`. It's gitignored,
so each developer generates their own. In the Firebase console, add the
Remote Config keys `version` and `buildNumber` to match `pubspec.yaml`.

[Contributing.md](Contributing.md) walks through these steps in detail.

### 3. Set up Supabase

Create the tables by running [`db/migrations/schema.sql`](db/migrations/schema.sql)
in the Supabase SQL editor. See [supabase_setup.md](supabase_setup.md) for the
full walkthrough.

### 4. Add your environment config

Configuration is passed in with `--dart-define-from-file`. Copy the example and
fill in your own keys:

```bash
cp env.example.json env.json
```

`env.json` is gitignored. Never commit real keys.

### 5. Run the app

```bash
make run
```

This runs `flutter run --dart-define-from-file=env.json`. For the web version, use:

```bash
make run-web
```

> **iOS home screen widget:** the app and the `WordOfTheDay` widget extension
> share data through the App Group `group.com.wml.vocabhub`. To run on a real
> device under your own Apple team, change the bundle IDs and the App Group in
> `ios/Runner/Runner.entitlements` and `ios/WordOfTheDay/WordOfTheDay.entitlements`.
> Update `HomeWidgetService.appGroupId` to match.

## Project structure

```
lib/
├── main.dart            # App entry point
├── base_home.dart       # Adaptive layout and bottom navigation
├── navbar/              # Main tabs: dashboard, explore, search, profile
├── profile/             # Profile feature (data / domain / presentation)
├── onboarding/          # First-run onboarding
├── pages/               # Standalone screens (splash, sign-in, …)
├── controller/          # App-wide controllers
├── providers/           # Riverpod providers
├── services/            # Supabase, auth, notifications, home widget, …
├── models/              # Data models (JSON serializable)
├── themes/              # Colours and theming
├── widgets/             # Shared UI components
└── utils/               # Helpers and Firebase options
android/  ios/  web/     # Platform projects (incl. home screen widgets)
db/migrations/           # Supabase schema and migrations
```

## Development

| Command | What it does |
| --- | --- |
| `make run` | Run the app with `env.json` (`RELEASE=1` for a release build) |
| `make run-web` | Run the web app on port 63133 |
| `make format` | Format the code (line length 100) |
| `make lint` | Run `flutter analyze` |
| `flutter test` | Run unit and widget tests |
| `flutter test integration_test` | Run integration tests on a device |

**Database changes:** update `db/migrations/schema.sql` *and* add a dated
migration file in the same PR. See [db/migrations/000-README.md](db/migrations/000-README.md).

## Contributing

Contributions are welcome. You can contribute code, or improve the words
themselves.

**Improving the words:** suggest an edit to any word directly in the app.
Edits are reviewed and are visible to everyone.

**Contributing code:**

1. Look through the [open issues](https://github.com/maheshj01/vocabhub/issues),
   or open one to discuss your idea. Use the bug report or feature request template.
2. Fork the repo and create a branch from `main`.
3. Make your change. Run `make format` and `make lint`, and add tests where it makes sense.
4. Open a pull request against `main` describing what changed and why.
   Include screenshots for UI changes.

New to the project? Start with [Contributing.md](Contributing.md) to get it
running locally. The [project wiki](https://github.com/maheshj01/vocabhub/wiki/Project-Specifications-and-Knowledge-base/)
covers specifications and background.

## Design

The UI follows [Material Design 3](https://m3.material.io/). The design files are
on [Figma](https://www.figma.com/file/xPCoi1IcW8M6TODTqjG9GZ/Vocabhub?type=design&node-id=0%3A1&mode=design&t=Lw5GoQIP0v9W0JQj-1).

<details>
<summary>Earlier designs</summary>

| v0.4.2: web redesign |
| :-: |
| <img src="https://github.com/maheshmnj/vocabhub/assets/31410839/a3eee2da-dd51-445c-bed7-45363ae9ed7f"/> |

| v0.2.2: dark mode (web) |
| :-: |
| <img src="https://user-images.githubusercontent.com/31410839/125232197-be28a180-e2f9-11eb-82db-980325528b55.png"/> |

| v0.2.0 |
| :-: |
| <img src="https://user-images.githubusercontent.com/31410839/121843891-b8429f00-cd00-11eb-8fc9-c242b8a6a19c.png"/> |

| v0.1.0 |
| :-: |
| <img src="https://user-images.githubusercontent.com/31410839/120900881-131b2d00-c655-11eb-8c00-6aafade70d29.png"/> |

</details>

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for release notes.

## License

VocabHub is released under the [Apache License 2.0](LICENSE).
Copyright © 2021 Mahesh Jamdade.
