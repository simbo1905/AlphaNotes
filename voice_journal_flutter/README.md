# Voice Journal — Flutter Pivot

This directory contains the Flutter proof-of-concept that mirrors the sticker gallery experience from the Svelte UI while remaining ready for future dictation integration.

## Project Highlights

- Static sticker gallery built with Material 3 theming.
- Supports both SVG and PNG sticker packs with runtime discovery.
- Sticker packs live under `assets/resources/<set-id>/` and are declared in `pubspec.yaml`.
- Default catalog ships with `general01` (SVG wellness set) and `animals01` (PNG animal set).
- Widget tests (TDD) cover the gallery layout, accessibility semantics, and tab navigation.

## Local Development (All Platforms)

```bash
cd voice_journal_flutter
flutter pub get
flutter test
flutter run        # choose an iOS Simulator or connected device
```

From repo root, `./build_test_run_web.sh` (POSIX `sh`, ShellCheck clean) runs tests, builds the web bundle, and opens `build/web/index.html` in your default browser on macOS.

### Enable Every Target Once Per Machine

```bash
flutter config --enable-web
flutter config --enable-macos-desktop
flutter config --enable-windows-desktop
flutter config --enable-linux-desktop
```

Verify with:

```bash
flutter devices
```

You should see entries for Android, iOS, Chrome (web), macOS, Windows, and Linux.

### Running the iOS Host in Xcode

Run these once per checkout to ensure CocoaPods stays in sync with the integration test plugin:

```bash
flutter build ios --config-only
(cd ios && pod install)
```

Then:

1. From this directory run `open ios/Runner.xcworkspace`.
2. Select an iOS Simulator (iPad works best for parity with the original app).
3. Press **Run** (⌘R). Xcode will use the Flutter-generated runner target.

Assets are bundled automatically; add new sticker sets via the import workflow below and rebuild to surface additional tabs in the gallery.

## Sticker Packs & Import Workflow

Stickers are organised as named sets under `assets/resources/`. Each set contains the image files and a `metadata.json` describing the title and source type (`svg` | `png`). The gallery loads every set automatically and renders them in tab order derived from the set ids (`animals01`, `general01`, etc).

### Requirements for PNG sticker imports

- Source directory must contain transparent-background PNG files (one folder per set).
- Originals should be higher resolution than the final app size to avoid upscaling artifacts.
- File names are converted into human-friendly labels (underscores and hyphens become spaces).

### Importing PNG stickers

Use the top-level script to resize and stage a new set:

```bash
cd voice_journal_flutter
./import_png_stickers.sh ../stickers/animals "Animals" animals01 512
```

- Argument order: `<source_dir> <title> [set_id] [max_size_px]`
- `source_dir` is the folder containing the raw PNG files (e.g., `stickers/animals`).
- `title` appears on the tab in the Flutter app.
- `set_id` (optional) controls the folder name under `assets/resources/`. If omitted, the script derives a slug and appends an incremented counter.
- `max_size_px` (optional) sets the resize bounding box (default `512`).

The script will:

1. Resize every PNG to the requested maximum dimension using macOS `sips`.
2. Rename files with the pattern `<slug>_<size>.png` (e.g., `parrot_512.png`).
3. Copy the processed images into `assets/resources/<set_id>/`.
4. Generate `metadata.json` with the provided title and type information.
5. Update the managed asset block in `pubspec.yaml` (between `# sticker_assets_begin` / `# sticker_assets_end`) so Flutter bundles the new set automatically.

Requires macOS `sips` and Python 3 for resizing and pubspec updates. After importing, run `flutter test` or rebuild the app. The gallery will detect the new set and surface an additional tab automatically.

SVG sets can be added manually by creating a new folder under `assets/resources/`, dropping in the SVG files, and providing a matching `metadata.json` with `"type": "svg"`. Ensure the folder name follows the `<slug><index>` convention so tabs have a predictable order.

## Testing

- Unit tests live under `test/unit/`, widget tests under `test/widget/`, and integration tests in `integration_test/`.
- `flutter test` runs the unit + widget suites.
- `flutter test integration_test -d macos` (or `-d windows`, `-d linux`, `-d ios`, `-d android`) executes the integration tests on a specific device/simulator. Installing platform toolchains such as CocoaPods (macOS/iOS) may be required.
- Additional golden or end-to-end coverage can be layered on without modifying the native runner.

## Roadmap Notes

Future iterations should explore:

1. Streaming transcription overlays once dictation is wired in.
2. Multi-language sticker sets and localization-aware copy.
3. Persistence (e.g., saving journals or sticker selections to local storage/cloud sync).

These have been captured to match the Voice Journal expansion goals.

## Build & Packaging Cheatsheet

| Platform | Run | Build |
| --- | --- | --- |
| Android | `flutter run -d android` | `flutter build apk` / `flutter build appbundle` |
| iOS | `flutter run -d ios` | `flutter build ios` |
| Web | `flutter run -d chrome` | `flutter build web` |
| Windows | `flutter run -d windows` | `flutter build windows` |
| macOS | `flutter run -d macos` | `flutter build macos` |
| Linux | `flutter run -d linux` | `flutter build linux` |

The build outputs (APK/AAB, .app bundle, .exe, .deb/binaries, or static web assets) can be wrapped with the standard packaging tools for each platform when you're ready to distribute.
