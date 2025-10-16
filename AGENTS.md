# Voice Journal Flutter Pivot — Agent Log

## Scope
Documented actions focus exclusively on the Flutter migration work. Previous Svelte-specific context has been intentionally omitted per request.

## Environment
- Working directory: `/Users/Shared/AlphaNotes`
- Flutter SDK: `3.35.6`
- Sandbox: full filesystem access, network enabled

## Tooling Policy
- Keep the stack constrained to Flutter, Dart, native SDKs, and Gradle/Kotlin for automation.
- Agents must validate scripts and workflows locally; do not ask the user to run unverified commands. The user performs exploratory testing only after functionality is proven.
- Do not introduce Ruby, CocoaPods, or gem-based tooling without explicit approval; prefer Swift Package Manager or direct frameworks for Apple targets.
- For legacy plugins that require CocoaPods, propose a migration path to SPM or remove them before adding new dependencies.
- Author scripts in shell, Dart, or Kotlin; delete or port any Ruby utilities encountered.

## Key Actions
1. **Created Flutter app scaffold** `flutter create voice_journal_flutter` to seed a universal project structure (mobile + web + desktop).
2. **Reorganised sticker assets** under `assets/resources/<set-id>/` and established `general01` (SVG) + `animals01` (PNG) packs with metadata descriptors.
3. **Added `import_png_stickers.sh`** to resize transparent PNG folders, normalise naming, emit metadata, and stage sets directly into the Flutter project.
4. **Evolved the sticker repository** (`lib/sticker_repository.dart`) to parse the asset manifest at runtime, support both SVG and PNG, and expose labelled sticker sets.
5. **Upgraded the gallery UI** (`lib/sticker_gallery.dart`) to a tabbed experience with lazy grid rendering, responsive layout, and accessible semantics across sets.
6. **Recorded project documentation** in `voice_journal_flutter/README.md` covering asset import workflow, build commands, TDD cadence, and roadmap.
7. **Structured tests** into unit/widget/integration layers and expanded coverage for multi-set behaviour:
   - `test/unit/sticker_repository_test.dart`
   - `test/widget/app_smoke_test.dart`
   - `test/widget/sticker_gallery_test.dart`
   - `integration_test/app_test.dart`
8. **Removed temporary web script** after switching to the direct developer workflow below.
9. **Executed analysis & tests**: `flutter analyze`, `flutter test`. (Integration tests require per-platform tooling like CocoaPods.)

## Developer Notes

To iterate on the Flutter web target, run inside `voice_journal_flutter/`:

```bash
flutter run -d chrome
Launching lib/main.dart on Chrome in debug mode...
Waiting for connection from debug service on Chrome...             11.2s
This app is linked to the debug service: ws://127.0.0.1:62805/R1IiqL51uhY=/ws
Debug service listening on ws://127.0.0.1:62805/R1IiqL51uhY=/ws

Flutter run key commands.
r Hot reload. 🔥🔥🔥
R Hot restart.
h List all available interactive commands.
d Detach (terminate "flutter run" but leave application running).
c Clear the screen
q Quit (terminate the application on the device).
```

Run once per checkout before opening Xcode to refresh pods:

```bash
cd voice_journal_flutter
flutter build ios --config-only
(cd ios && pod install)
```

## Platform Enablement Commands
```bash
flutter config --enable-web
flutter config --enable-macos-desktop
flutter config --enable-windows-desktop
flutter config --enable-linux-desktop
flutter devices
```

## Build & Run Matrix
| Platform | Run | Build |
| --- | --- | --- |
| Android | `flutter run -d android` | `flutter build apk`, `flutter build appbundle` |
| iOS | `flutter run -d ios` | `flutter build ios` |
| Web | `flutter run -d chrome` | `flutter build web` |
| Windows | `flutter run -d windows` | `flutter build windows` |
| macOS | `flutter run -d macos` | `flutter build macos` |
| Linux | `flutter run -d linux` | `flutter build linux` |

## Test Execution Cheatsheet
```bash
flutter test                         # unit + widget suites
flutter test integration_test -d macos  # or windows/linux/android/ios once toolchains ready
```

## Pending / Next Steps
- Install platform prerequisites (e.g., CocoaPods) before running integration tests on those hosts.
- Extend tests with goldens or end-to-end flows as voice dictation and persistence features are ported into Flutter.
- Wire native dictation bridge once architectural decisions are finalized.
- Batch additional sticker packs by preparing high-res transparent PNGs, running `./import_png_stickers.sh`, and verifying new tabs via `flutter test`.
