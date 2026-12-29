# 🎵 One Track

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-app-3DDC84?logo=android&logoColor=white)

A music player that plays one song. Pick a track from your phone, give it a cover, press play.

## ✨ Features

| | |
|---|---|
| 🎧 **One track** | Choose any audio file from your phone. The app keeps its own copy, so it is still there after a restart. |
| 🖼️ **Your cover** | Tap the artwork to change it. A blurred copy tints the whole screen. |
| ⏯️ **Simple controls** | Play, pause, seek, and jump back 10 seconds. |
| 🔂 **Repeat** | Loop the track. The setting is remembered. |
| ♿ **Accessible** | Playback controls and the cover have screen reader labels. |

## 🚀 Getting started

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) (built with 3.50.0) and an Android device or emulator.

```bash
git clone https://github.com/iwhozaifa/oneshot-music.git
cd oneshot-music
flutter pub get
flutter run
```

Build an APK:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. It is signed with the debug key, so set up your own signing before publishing it.

## 🧪 Checks

```bash
flutter analyze
flutter test
```

## 📦 Built with

| Package | Used for |
|---|---|
| [`just_audio`](https://pub.dev/packages/just_audio) | 🔊 Playback, seeking and looping |
| [`file_picker`](https://pub.dev/packages/file_picker) | 📂 Choosing the track and cover |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | 💾 Remembering the track, cover and repeat setting |
| [`path_provider`](https://pub.dev/packages/path_provider) | 📁 Finding the app's private storage |
| [`material_ui`](https://pub.dev/packages/material_ui) | 🎨 Material widgets |

## 🗂️ Project layout

```text
lib/main.dart         the whole app
test/title_test.dart  test for turning a file name into a title
android/              Android project
```

## 🏁 Milestones

All on 15 December 2026 (UTC+5):

| Time | Milestone |
|---|---|
| 11:15 | 🌱 Flutter project created, packages added |
| 11:17 | 🎨 Player written, with its test |
| 11:18 | 🔧 Moved to the current `file_picker` API and `material_ui` |
| 11:19 | ✅ Analyzer clean, test passing |
| 11:57 | 📱 First release APK confirmed built |

The app was written before it had a git repo. The commits were rebuilt later from the session log: their times are the logged times, and the first version of `main.dart`, written in one go, is split by component.

## ⚠️ Known limits

- Playback stops when you leave the app. There are no lock screen controls.
- Android only.
- Not yet tested on a real phone.
