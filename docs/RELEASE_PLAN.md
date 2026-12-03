# Android beta roadmap

Keep the app offline-first. This increment improves preliminary calculations and input validation. Cable ampacity/derating, protective device selection and detailed AC heat loads are not yet implemented. Next: device build and smoke testing, discipline navigation, BOQ pricing, backup and additional verified tools. Run flutter pub get, flutter analyze, flutter test and the Codemagic Android APK workflow on development/v1.0. Use separate secure signing credentials for release; never commit them.

## Increment 2
Searchable discipline catalogue; eight new offline calculation screens with formulas, assumptions, validation and project saving; calculation record viewing and copying. The new tools are not automatic BOQ quantity inputs. Automated tests are added but require a Flutter build environment.

## Increment 3: BOQ and costing
One autosaved estimate per project; manual items or draft calculation import, editable material/labour rates, local reusable price library, configurable waste/transport/overhead/profit/combined tax, multi-page PDF and spreadsheet-compatible CSV. Default tax and rates are zero; no Ghana tax compliance claim. Existing estimates retain snapshots of library rates. SQLite v1 to v2 migration requires device testing. PDF currently uses ASCII-compatible text (unsupported characters are replaced); CSV retains Unicode. Native XLSX and logo assets are deferred. Imported cable/pipe quantities require manual measurement. Run tests and verify export and migration on Android.

## Increment 4: project workspace and backup
SQLite v3 migration adds project metadata, calculation labels and building/floor/room tags, and local company profile. Projects can be searched, edited and duplicated with records and estimates. Full project calculation PDF and copy are available. JSON backup covers projects, calculations, estimates and prices; restore validates then transactionally imports independent copies with fresh IDs, never replacing existing records. Backup is unencrypted and does not include company profile preferences. Company profile name and preparer are used for new BOQs and calculation reports. PDF Unicode and logo support remain pending. Test migration, file picker, restore, reports, and duplication on Android before release.

## Increment 5: expanded calculator catalogue
23 additional engineering calculators and screening tools, bringing the total to 36 plus BOQ. Electrical capacity, power factor, UPS battery energy, measured phase deviation, user-supplied cable correction factors and breaker loading inequality; HVAC, hydraulic, lighting, take-off and conversions; fire water arithmetic and approved-count inventory. All fire tools require externally established design inputs and are not fire-code compliance or equipment selection. No standards tables or default regulatory values have been introduced. Detailed AC heat-balance, cable table selection and final protection coordination remain separate future work. Added 26 test cases; build/test execution and professional validation outstanding.

## Increment 6: release preparation
Native XLSX snapshots using OOXML and ZIP, typed cells and XML escaping, branded PDF headers and build-bundled Noto Sans fonts, Android vector icon/launch screen, beta version and pinned Flutter 3.35.7 with Java 17, analysis and test gates in Codemagic. Removed misleading automatic supply recommendations and unused cable-sizing heuristics. Added workbook tests. Full Unicode coverage, actual official Ikanos logo, production signing, compiler and Android device verification remain outstanding. No build has yet been confirmed.

## Beta build remediation
Run 47226806588 resolved dependencies and passed all 54 tests but failed compiling image 4.11.0 against archive 4.0.9 (missing decodeLazy). Pin image 4.7.2 and archive 4.0.9 as a compatibility measure; verify in CI. Replace analyzer-reported deprecated dropdown, colour, radio selection and PDF table APIs, remove redundant null check, update checkout/setup-java actions to v5 and make analyzer warnings fatal. Beta 0.9.0-beta.2+3.
