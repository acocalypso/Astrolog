# AstroLog — Android & iOS

Independent offline-first astrophotography journal for DWARF II, DWARF 3, DWARF mini, DRACO and other telescopes. Not affiliated with DWARFLAB.

## Development version 0.1.0

Shared Flutter/Dart source in lib/; SQLite local persistence; German and English; Material 3 dark/light/red color themes. Create, edit, delete and favorite observations; search/filter by device or project; capture parameters, weather, processing and notes; dashboard with recent entries, completed-entry integration, nights, targets, quality, accepted-frame rate and monthly/device/filter/project breakdowns. Local photo gallery with zoom. Imports stacked JPEG/PNG and original FITS attachments through the OS file picker; copies to app storage; basic file signature and 200 MiB limit. FITS is not decoded or stacked by the app. CSV and JSON metadata export, and separate original image export in the editor.

## Getting started

Install stable Flutter (Dart >= 3.14 / Flutter >= 3.50.1), Android Studio/Android SDK and, for iOS, macOS with Xcode and CocoaPods as required by your Flutter version. The native platform runners are generated from Flutter templates, rather than checked in at this stage:

    git clone https://github.com/acocalypso/Astrolog.git
    cd Astrolog
    bash tool/bootstrap.sh
    flutter analyze
    flutter test
    flutter run

Windows PowerShell: create a temporary Flutter project with flutter create --no-pub --platforms=android,ios --org de.acocalypso --project-name astrolog <temporary-directory>; copy its android and ios folders into this repo; run flutter pub get.

Android debug APK:

    flutter build apk --debug

iOS simulator on macOS:

    flutter build ios --simulator --debug

For a release, configure Android signing and iOS signing/bundle ID in the generated runners. Do not commit keys or signing credentials. Review and commit generated platform runners and pubspec.lock once the first builds pass.

## DWARF import

In the DWARFLAB app, save the stacked image to your phone or export it to Files. In AstroLog, create a new entry and choose Import images / FITS. Pick the downloaded JPG/PNG (or original FITS) and save. The app does not connect to the telescope and does not depend on a private DWARFLAB API. Exposure and other metadata are entered manually.

## Scope and status

This is an initial mobile codebase, not a finished or certified production release. No cloud server, account registration, synchronization, admin/CMS/blog, automated FITS previews, PDF export, complete backup/restore, or direct device integration yet. Projects, equipment and locations are currently journal fields, not independent managed records. No fake account or admin screens. JSON/CSV are metadata exports, not restorable backups; separately save images before uninstalling. System backups may include app data depending on platform configuration. No runtime analytics or tracking. Before public distribution, configure verified publisher identity, privacy disclosures, accessibility, platform store requirements and signing; review applicable law.

Tests are included; see the Mobile CI workflow for actual build results. Device testing remains necessary.

## Architecture

- lib/model.dart: shared journal schema and statistics
- lib/store.dart: local SQLite and file storage
- lib/main.dart: shared Material UI, editing, gallery, export and preferences
- test/model_test.dart: integration calculations and model tests
- tool/bootstrap.sh: generate Android/iOS native projects without changing the shared code

Next: run CI, pin resolved dependencies and check in native runners, device tests (large photos, storage, persistence, navigation, language), safe full backup/import, optional authenticated API compatible with the web master specification.

## Dependency policy

See [DEPENDENCIES.md](DEPENDENCIES.md). Daily Dependabot updates and a weekly audit are configured. Review CI before merging updates.

## Branding (0.1.1)

The supplied AstroLog artwork is included as compact WebP copies in `assets/branding/` (cropped 192px launcher mark and 320px portrait splash). Flutter shows the portrait artwork while local storage initializes, without an artificial delay. Native launch screens use a centered mark on midnight navy; Android 12+ uses the OS splash API. `tool/branding.dart` generates Android launcher/adaptive icons and iOS asset catalogs each time `bash tool/bootstrap.sh` runs. For store-quality icons, replace `icon.webp` with higher-resolution square artwork before regenerating. Existing native runners can be updated with `dart run tool/branding.dart` after `flutter pub get`.
