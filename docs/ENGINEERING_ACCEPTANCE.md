# Engineering acceptance and release gate

Status: **OPEN — do not dispatch an APK build**. Passing Flutter analysis and tests is not engineering acceptance.

## Requirements and implementation scope

| Requirement | Current implementation | Remaining acceptance |
|---|---|---|
| Tool-specific controls and editable reference values | Dedicated workflows and field-specific presets; generic room metadata removed | Review every screen against design and device acceptance cases |
| Electrical sizing | Known totals, load schedules, project imports, embedded cable selection | Check expanded IEC-derived tables and correction factors against current Ghana requirements, including earth fault and disconnection constraints |
| Generator | Known kW/kVA, appliance schedules, backup selection, project imports, steady and starting screens | Manufacturer transient response, duty and derating verification |
| Lighting and AC | Multi-zone schedules, preliminary equipment counts and capacity, detailed cooling mode | Verify reference illuminance and heat-gain assumptions; validate performance at design conditions |
| Water supply | Fixture/known flow route sizing; branched fixed-demand network, bore and pressure checks | Verify fixture diversity, pipe dimensions/pressure classes and local rules; looped networks not supported |
| Drainage | Partial-flow Manning bore sizing | Verify permitted slopes, discharge units, venting and actual pipe series; network sizing remains open |
| Ventilation | Occupancy/area, ACH, specified flow | Ghana occupancy-specific outdoor-air and exhaust tables not verified; multiple-zone system not supported |
| Fire protection | Existing demand/storage tools plus pressure-dependent serial sprinkler hydraulics | Applicable approved hazard criteria, design area, duration, sprinkler listings, branched/looped fire hydraulics and fire pump selection remain open |
| Manufacturer selection | Pump curve comparisons using entered sourced points; example nominal equipment series | Populate verified model-specific local catalogues, revision and conditions; no claim of actual product availability |
| Projects and BOQ | Saved records, selected project loads, selected pipe/lighting/AC/generator/cable take-off | Validate duplicate avoidance, physical Android save/edit/reopen, backup and upgrade from existing SQLite data |

## Source register

- Ghana Building Code GS 1207:2018: https://codes.iccsafe.org/content/GHBCBC2018 (edition identified; full relevant provisions not verified in this review). Parts 8, 28–30 and applicable fire systems provisions require review.
- Ghana Electrical Wiring Code GS 1009:2024: https://gsa.gov.gh/2026/10/gsa-energy-commission-unveil-revised-ghana-electricity-wiring-code/ (GSA confirms launch 22 September 2026; full revised tables not available from this announcement).
- Approved standards and permissions to reproduce data: https://gsa.gov.gh/standards/ (GSA sells printed/electronic copies; request applicable standards and confirm permitted software use).
- GNFS fire certification: https://gnfs.gov.gh/fire-certification/ and https://afcas.gnfs.gov.gh/ (approval/drawings framework, not design tables).
- Pump curve method: https://www.grundfos.com/uk/learn/ecademy/all-courses/the-extended-course-on-basic-pump-principles/important-considerations-when-selecting-and-sizing-a-pump (system/pump curve intersection, not model-specific performance data).

Every embedded engineering reference requires identifiable source, revision, units, applicable conditions, independent transcription and benchmark checks. Do not describe an illustrative preset as a Ghana requirement. Do not copy unlicensed proprietary standard tables into a distributed app. Obtain product-specific data for actual speed, duty, temperature, installation and configuration; do not extrapolate unverified ratings.

## Acceptance before manual dispatch

1. All open requirements above either implemented and verified, or explicitly narrowed by the product owner; full scope is currently not satisfied.
2. Current branch CI analyzer and all tests passed; independently benchmark critical sizing cases and complete physical Android QA when an authorized test build is available.
3. Obtain applicable GSA standards and permission to use necessary data; confirm GNFS-approved fire design criteria and manufacturer data.
4. Preserve existing project data, security, debug signing and test checks. Only after engineering source review is complete, dispatch the workflow with engineering_review_complete=true; do not use a push-triggered CI run as APK verification.
