# Ikanos MEP ToolBox

Offline-first Flutter mobile application for preliminary engineering calculations and cost estimates. Development branch: Android beta 0.9.0-beta.1.

## Included

36 engineering tools across electrical, mechanical, plumbing, lighting, fire protection, site measurements and conversions; BOQ pricing in Ghana cedis; project workspaces, calculation reports, reusable prices, local backup and restore, PDF, CSV and native XLSX exports.

No account or AI service is required. Engineering and fire outputs are preliminary screening only, not code-compliant designs or equipment approvals.

## Build Android beta

Use Flutter 3.35.7 and Java 17. Run:

```sh
bash scripts/prepare_android.sh
flutter pub get
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter build apk --debug
```

The preparation script generates Android platform files if needed and obtains pinned upstream Noto Sans fonts for offline reports. Network access is needed at build time, not for core app usage.

For cloud builds select the development/v1.0 branch in Codemagic and run the android-apk workflow. The artifact is MEP-ToolBox-beta.apk. A debug-signed beta is for internal testing, not a commercial release. A release requires an independently controlled persistent signing key, signed AAB/APK, physical device checks, dependency verification and engineering review.

Backups are unencrypted JSON. Restore imports independent copies and does not overwrite existing records. Exported XLSX values are numeric snapshots, not live spreadsheet formulas.
