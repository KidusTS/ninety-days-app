# 90 Days

A fully **offline** Android app for a 90-day personal growth challenge. Pick the
skills you want to focus on, get a weekly schedule built for you, and track
every day. No account, no ads, no analytics, no internet access.

<p>
  <img src="screenshots/welcome.png" width="23%" alt="Welcome" />
  <img src="screenshots/plan-builder.png" width="23%" alt="Plan builder" />
  <img src="screenshots/today.png" width="23%" alt="Today" />
  <img src="screenshots/progress.png" width="23%" alt="Progress" />
</p>

## Features

- **Build your own plan.** Choose from 14 focus areas (programming, languages,
  strength, drawing, writing, mindfulness and more) and set sessions per week.
  A balanced weekly schedule and three monthly phases are generated on your
  phone.
- **Or use the ready-made plan.** The original 90-day personal development
  schedule is bundled as a preset.
- **Runs.** Start a plan on any date, and run several at once. Each run is
  tracked independently.
- **Today.** Tick off tasks, skip them without guilt, or switch on a minimal
  routine for a hard day. Browse other days with the arrows.
- **Journey, Progress and Guide.** See the whole 90 days, your streak and
  weekly targets, and your plan's rules and routines.
- **Reminders.** One switch on the Today screen turns on local reminders for
  your tasks. Nothing leaves the device.
- Light and dark themes, haptics, and smooth motion.

## Privacy

The app has no `INTERNET` permission in release builds and contains no network
code. All data is stored on the device with `shared_preferences`. The only
permissions are notifications, vibration and start-up after reboot (so
reminders survive a restart). Uninstalling the app deletes your data.

## Install

1. Download the APK from the
   [Releases](../../releases) page. `arm64-v8a` suits almost every modern
   phone; the universal APK works everywhere.
2. Open it on your phone and allow "install from this source" if asked.
3. Optionally compare the SHA-256 checksum in the release notes.

Requires Android 7.0 (API 24) or newer. Android only.

## Build from source

You need Flutter (stable, Dart 3.12+) and the Android SDK.

```sh
flutter pub get
flutter test
flutter run                 # debug on a device or emulator
flutter build apk --release --split-per-abi
```

### Release signing

Without a keystore, release builds fall back to the debug key (fine for local
use, not for publishing). To sign with your own key, run
`tool/make_keystore.ps1` once. It creates `android/app/upload-keystore.jks`
and `android/key.properties`, both gitignored. Keep a backup of the keystore:
if you lose it, installed copies can't be updated by new releases.

## Project layout

```
lib/
  core/        theme, motion, shared widgets
  features/
    schedule/  plan model and parsing
    plan/      focus-area catalog and plan generator
    runs/      runs (start dates) and storage
    today/ journey/ progress/ guide/ reminders/ home/ splash/
assets/
  catalog/focus_areas.json   the focus areas used by the plan builder
90_day_personal_development_schedule.json   the ready-made preset plan
```

Built with Flutter, Riverpod and Material 3.

## License

[MIT](LICENSE). The bundled Inter typeface is under the SIL Open Font License;
see [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt).
