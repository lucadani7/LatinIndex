# LatinIndex

LatinIndex is a Flutter application for exploring Latin music subgenres, artists, subgenre comparisons, and rhythmic practice through the interactive **Rhythm Lab**.

## Features

- **Latin Music Atlas & Subgenre Explorer**: Browse Latin music subgenres, view details, and navigate across dedicated sections in `LatinIndexShell`.
- **Subgenre Comparison**: Compare subgenres side by side.
- **Artists Directory**: Explore notable artists associated with Latin music styles.
- **Rhythm Lab**:
  - `RhythmLabController` managing tempo (BPM), quick BPM presets, tap tempo, swing/subdivision, count-in steps, and accent-only mode.
  - `PcmRhythmAudioEngine` generating 16-bit mono PCM rhythm audio.
  - Interactive transport and study mode controls in `RhythmLabScreen` and `RhythmLabPlayerCard`, synchronized with subgenre selection via lifecycle updates.
- **Theme & Localization**: Supports light and dark themes as well as locale switching (including English and Romanian) with preferences persisted via `shared_preferences`.

## Tech Stack

- **Framework**: Flutter (Dart)
- **Key Packages**: `audioplayers`, `google_fonts`, `shared_preferences`
- **Target Platforms**: Web (configured as an installable Progressive Web App for desktop and mobile browsers)

## Getting Started

1. Install dependencies: `flutter pub get`
2. Run static analysis and tests: `flutter analyze && flutter test`
3. Run the application locally: `flutter run`

## Web & PWA Build

Build the production web bundle in `build/web`:

    flutter build web --release

The web target includes `web/manifest.json`, `web/index.html`, and service worker support so users on desktop and mobile browsers can install LatinIndex as a Progressive Web App.

### Deploying to Vercel

`vercel.json` is configured to serve PWA assets (`manifest.json`, `flutter_service_worker.js`, `flutter_bootstrap.js`, `assets/`, `icons/`, etc.) directly while routing SPA paths to `/index.html`.

Deploy the production build with:

    npx vercel --prod build/web
