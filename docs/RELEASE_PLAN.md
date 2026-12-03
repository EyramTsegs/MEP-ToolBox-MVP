# Android beta roadmap

Keep the app offline-first. This increment improves preliminary calculations and input validation. Cable ampacity/derating, protective device selection and detailed AC heat loads are not yet implemented. Next: device build and smoke testing, discipline navigation, BOQ pricing, backup and additional verified tools. Run flutter pub get, flutter analyze, flutter test and the Codemagic Android APK workflow on development/v1.0. Use separate secure signing credentials for release; never commit them.

## Increment 2
Searchable discipline catalogue; eight new offline calculation screens with formulas, assumptions, validation and project saving; calculation record viewing and copying. The new tools are not automatic BOQ quantity inputs. Automated tests are added but require a Flutter build environment.

## Increment 3: BOQ and costing
One autosaved estimate per project; manual items or draft calculation import, editable material/labour rates, local reusable price library, configurable waste/transport/overhead/profit/combined tax, multi-page PDF and spreadsheet-compatible CSV. Default tax and rates are zero; no Ghana tax compliance claim. Existing estimates retain snapshots of library rates. SQLite v1 to v2 migration requires device testing. PDF currently uses ASCII-compatible text (unsupported characters are replaced); CSV retains Unicode. Native XLSX and logo assets are deferred. Imported cable/pipe quantities require manual measurement. Run tests and verify export and migration on Android.

## Increment 4: project workspace and backup
SQLite v3 migration adds project metadata, calculation labels and building/floor/room tags, and local company profile. Projects can be searched, edited and duplicated with records and estimates. Full project calculation PDF and copy are available. JSON backup covers projects, calculations, estimates and prices; restore validates then transactionally imports independent copies with fresh IDs, never replacing existing records. Backup is unencrypted and does not include company profile preferences. Company profile name and preparer are used for new BOQs and calculation reports. PDF Unicode and logo support remain pending. Test migration, file picker, restore, reports, and duplication on Android before release.
