# MEP Toolbox

Offline-first MEP (Mechanical, Electrical, Plumbing) field calculator for engineers.
Rule-based, no AI, no login required.

## What's included

- Electrical Load Calculator
- Cable Sizing Tool
- Lighting Design Tool
- Plumbing Sizing Tool
- Air Conditioning Calculator
- BOQ Generator (PDF + CSV/Excel export)
- Saved Projects (local SQLite storage — works fully offline)

## How to get an installable APK (from your phone, no laptop needed)

### Step 1 — Upload this project to GitHub
1. Create a new **empty** repository on GitHub (e.g. `mep-toolbox`) — don't add a README when creating it.
2. Using the GitHub mobile app (or github.com in your browser): upload every file in this folder,
   keeping the folder structure (`lib/`, `pubspec.yaml`, `codemagic.yaml`, etc.) exactly as-is.
   - GitHub's "Add file → Upload files" supports dragging in whole folders on most mobile browsers.

### Step 2 — Connect to Codemagic
1. Go to codemagic.io and sign up (free tier is enough for this).
2. Add your GitHub repo as a new app.
3. Codemagic will detect the `codemagic.yaml` file automatically — it defines a workflow called
   **"MEP Toolbox - Android APK"**.
4. Start a build using that workflow.

### Step 3 — Download your APK
- When the build finishes, Codemagic gives you a downloadable `.apk` file (under Artifacts).
- Download it straight to your phone and install it (you may need to allow "install from unknown sources").

## Notes on the Android folder

You won't see an `android/` folder in this project — that's intentional. The `codemagic.yaml`
build script runs `flutter create --platforms=android .` automatically on first build to generate
it, which is more reliable than hand-writing Gradle files. You don't need to do anything for this —
it just works when Codemagic runs the build.

## Data & offline behavior

- All projects and calculations are stored locally on-device using SQLite (`sqflite`).
- No backend, no account, no internet connection required to use the app.
- The database schema conceptually mirrors Users / Projects / Calculations, but since this MVP has
  no login, everything lives in local `projects` and `calculations` tables.

## Formulas used (quick reference)

These are simplified field rules of thumb — always verify against full design calculations and
local code before construction. See `lib/utils/calculators.dart` for the exact logic.
