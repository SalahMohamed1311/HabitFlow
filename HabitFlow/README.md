# HabitFlow
**Build Better Habits, One Day at a Time.**

A local-first Material 3 Flutter application for Android and iOS. This delivery contains complete Dart application source, authored tests, Android configuration overlays, and university submission content.

## Verification status — read first
**Source written only. No dependencies were installed, no Flutter/Dart commands were run, and no analysis, tests, compilation, simulator sessions, or device checks were performed by the authoring agent.** There are no claimed passing results or fabricated screenshots. Local verification is your responsibility.

This is a **source delivery to copy into a locally generated Flutter mobile project**, not an Xcode/Gradle scaffold generated in this environment. Flutter generates its own SDK-specific wrapper, Xcode project, assets, plugin registrant, and local configuration on your Mac. See the exact handoff below. Do not attempt to run this directory before generating that scaffold.

## Toolchain / dependencies
Target baseline: Flutter **3.35 or newer stable**, bundled Dart **3.9 or newer**, Java 17, Android compile/target SDK 35, Android minSdk 24, iOS deployment target 13.0 or higher. The pubspec declares compatible stable release lines, **not a claim that they are the newest packages**. Dependency resolution has not been performed, so no fabricated pubspec.lock is supplied. Keep your locally resolved lockfile in version control.

Required packages are provider, sqflite, shared_preferences, http, fl_chart, table_calendar, flutter_local_notifications and intl. Additional supporting packages are path (portable database path), timezone (DST-aware scheduling), and flutter_timezone (device IANA timezone). Development uses flutter_test, flutter_lints, and sqflite_common_ffi. No image/font assets or remote CDNs are needed by the UI.

## Local installation — commands for YOU only
The following are instructions, not executed commands. First save this delivery outside the destination folder.

```sh
flutter --version
flutter create --org com.habitflow --project-name habitflow --platforms android,ios habitflow
```

1. Copy this delivery's `lib/`, `test/`, `pubspec.yaml`, and `analysis_options.yaml` into your generated `habitflow/`, replacing generated Dart/tests. Remove the generated `test/widget_test.dart`; it targets Flutter's counter sample, not this app.
2. Copy `docs/` and this README for your submission.
3. Copy **the contents of** `platform_overlays/android/` over the generated project's `android/`. Do not copy the `platform_overlays` directory itself into `android`.
4. Confirm MainActivity is at `android/app/src/main/kotlin/com/habitflow/habitflow/MainActivity.kt`. Remove any old MainActivity if a different organization/name was used. Namespace/application ID in the overlay are `com.habitflow.habitflow`.
5. Follow [iOS setup](docs/PLATFORM_SETUP.md) and check Android Gradle requirements there. Preserve Flutter-generated root Gradle settings, Gradle wrapper, Xcode project, and `local.properties`.
6. On your Mac, in the generated project:

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

For FFI tests, if your environment reports missing SQLite native libraries, ensure your macOS development environment provides SQLite. Do not replace production sqflite with FFI; FFI is injected only into database tests.

### Release checks you perform later
- Resolve signing, bundle identifier, provisioning and team in Xcode.
- Replace Android debug signing in the overlay before distribution.
- If targeting app stores, update target SDK/toolchain to their submission requirements at submission time. SDK 35 is the authored baseline, not a guarantee of 2026 store eligibility.
- Capture real screenshots and record actual test outcomes in `docs/TEST_PLAN.md`.

## Application flow
Splash → onboarding (first launch or reset) → responsive navigation shell. Tabs: Today, Insights, History, Categories, Settings. Achievements open from Settings. Add/edit opens from Today or Categories. Settings also lists archived habits for restoration.

## Key behavior
- Every day / weekdays / weekends scheduling; search and category/completion filters.
- Transactional SQLite CRUD; date-unique check-ins; correction of historical check-ins.
- Delete is intentionally **soft deletion**. Archived/deleted history and earned completion counts remain available. No permanent purge control is provided.
- Schedule revisions retain the behavior of **earlier calendar days**. Multiple changes on the same day share a revision: the last change governs that day. Same-day completed logs remain counted even if the schedule is subsequently changed or deleted.
- Statistics use actual schedule opportunities and actual logs; no synthetic seeded habits. Only default categories are seeded.
- Quotes fetch once per local date when cached, with manual refresh, 10-second timeout and fallback.
- Notifications are opt-in, local, inexact, timezone-aware weekly requests. They do not claim exact delivery, and a completion does not cancel its repeating reminder. See limitations below.
- Settings persist theme, onboarding, notifications, and the daily quote cache via SharedPreferences.

## Notification limits / limitations
Each scheduled weekday consumes one request (daily = 7). A cross-platform cap of 60 requests avoids the iOS pending-request ceiling. If exceeded, reminders are cleared and an explanatory warning is shown; habit data still saves. No exact-alarm special access is required on Android. OS battery restrictions, Do Not Disturb, Focus, denied permission, force-stop, device restarts and timezone changes must be tested on real devices. Android reboot receivers restore plugin schedules; foreground resume re-resolves local timezone and reschedules. iOS pending requests are managed by the OS. Notification taps open the application normally; no habit deep-link route is implemented. There is no cloud backup, account sync, export, custom weekday picker, or web/desktop production support.

## Structure and complete delivery index
See [DELIVERY.md](DELIVERY.md) for exact paths and phase handoffs. Reusable UI lives in `widgets/`; calculations in a pure Dart `StatisticsEngine`; the provider orchestrates the database/services. Statistics do not need a separate provider because they are derived from the same immutable database snapshot.

## Submission materials
- [Architecture](docs/ARCHITECTURE.md)
- [Database](docs/DATABASE.md)
- [REST API](docs/REST_API.md)
- [Features and requirement mapping](docs/REQUIREMENTS.md)
- [Platform configuration](docs/PLATFORM_SETUP.md)
- [Testing plan](docs/TEST_PLAN.md)
- [Five-member ownership](docs/TEAM.md)
- [Viva questions](docs/VIVA.md)
- [Demo script](docs/DEMO_SCRIPT.md)
- [PDF report content](docs/REPORT.md)
- [PowerPoint slide content, 13 slides](docs/PRESENTATION.md)

The report and slide deck are **submission content**, as requested, not generated PDF/PPTX binaries. Paste them into Word/PowerPoint/Keynote, insert your real screenshots and verified results, then export PDF and PPTX. No screenshot or test-result placeholders are represented as actual evidence.
