# Android beta roadmap

Keep the app offline-first. This increment improves preliminary calculations and input validation. Cable ampacity/derating, protective device selection and detailed AC heat loads are not yet implemented. Next: device build and smoke testing, discipline navigation, BOQ pricing, backup and additional verified tools. Run flutter pub get, flutter analyze, flutter test and the Codemagic Android APK workflow on development/v1.0. Use separate secure signing credentials for release; never commit them.

## Increment 2
Searchable discipline catalogue; eight new offline calculation screens with formulas, assumptions, validation and project saving; calculation record viewing and copying. The new tools are not automatic BOQ quantity inputs. Automated tests are added but require a Flutter build environment.
