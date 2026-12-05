# Engineering acceptance and release gate

Status: **Engineering acceptance OPEN.** Passing Flutter analysis and tests is not engineering acceptance. The owner explicitly authorized opening the gate for a preliminary debug APK on 2026-12-05. The device-test build does not assert Ghana code compliance or production readiness.

## Requirements and implementation scope

| Requirement | Current implementation | Remaining acceptance |
|---|---|---|
| Tool-specific controls and editable reference values | Dedicated workflows and field-specific presets; generic room metadata removed | Review every screen against design and device acceptance cases |
| Electrical sizing | Known totals plus unified room/appliance schedule, circuit assignment, per-phase currents, connected-load final circuit sizing, main/sub-DB and feeder selection | Check expanded IEC-derived tables and correction factors against current Ghana requirements, including earth fault and disconnection constraints |
| Generator | Known kW/kVA plus detailed project schedule backup-only and worst-phase generator rating/starting screen, legacy project imports | Manufacturer transient response, duty and derating verification |
| Lighting and AC | Multi-zone schedules, preliminary equipment counts and capacity, detailed cooling mode | Verify reference illuminance and heat-gain assumptions; validate performance at design conditions |
| Water supply | Fixture/known flow route sizing; branched fixed-demand network, bore and pressure checks | Verify fixture diversity, pipe dimensions/pressure classes and local rules; looped networks not supported |
| Drainage | Partial-flow Manning sizing and connected gravity tree with downstream flow, actual design depth/velocity, invert schedule | Verify permitted slopes, fixture-unit diversity, venting, actual pipe series and applicable code; storm/surcharged systems are outside current scope |
| Ventilation | Occupancy/area, ACH, specified flow, independent outdoor/exhaust zone schedules and shared single-supply recirculating AHU efficiency | Ghana occupancy-specific rates not verified; evaluate all design conditions and any secondary recirculation separately |
| Fire protection | Demand/storage, serial and branched/looped pressure-dependent hydraulic calculations; sourced fire pump duty/curve comparison | Applicable approved hazard criteria, operating design area, duration, sprinkler and pump listings, actual supply/driver conditions and GNFS approval remain external |
| Manufacturer selection | Persistent offline equipment reference library plus 59 bundled product/configuration references with source/revision/conditions, generator/UPS/breaker matching, AC/luminaire data transfer and model BOQ labels; water/fire pump curve reuse, backup support | Expand the initial dataset, verify local supplier availability, complete model-level pump/fan curves and product-specific selection; no claim of product availability |
| Projects and BOQ | Saved records, compatible engineering duty transfers, selected take-offs including gravity network, persistent BOQ import IDs remapped on copy/restore | Physical Android save/edit/reopen and upgrade QA; legacy BOQs have no historical import IDs and require one-time manual review |

## Detailed electrical design scope

One main DB and a single tier of sub-DBs, all on the chosen 230 V or 400/230 V supply. Room items record actual input watts, quantity, power factor, demand percentage, circuit, backup inclusion and simultaneous additional starting kVA. Final circuits use full connected kVA; board feeders use entered simultaneous demand per phase. Phase allocation is manual or greedy automatic. DB ways are outgoing pole positions, not DIN modules. Cable selection screens use entered route conditions and a conservative impedance allowance, not a detailed unbalanced voltage-drop or neutral/harmonic calculation. Optional verified prospective fault / breaker capacity and let-through inputs screen the entered device; actual fault calculation, disconnection, short-circuit withstand, RCD/SPD/AFDD needs, discrimination, earthing, neutral sizing, manufacturer DB assembly configuration and local code remain engineering review items. No multi-level sub-DB hierarchy or single-phase sub-DBs on a three-phase supply yet. Saved schedules reopen as editable copies; avoid overlapping revisions in BOQ. Lighting and AC zone imports reuse quantity and established electrical input only, preserve source ID, and reject duplicate zone imports. Generator output retains the backup room and appliance breakdown. Electrical load now opens the detailed workflow; quick load mode remains separately available.

References: https://www.electrical-installation.org/enwiki/Installed_apparent_power_(kVA), https://www.electrical-installation.org/enwiki/Diversity_factor, https://www.electrical-installation.org/enwiki/Conductor_sizing:_methodology_and_definition, https://www.electrical-installation.org/enwiki/Calculation_of_voltage_drop_in_steady_load_conditions.

## Additional numerical sources

- EPA EPANET 2.2 network-model reference: https://epanet-manual.readthedocs.io/en/dev/3_network_model.html (Hazen-Williams and emitter pressure-flow model; Ikanos implements its own mixed head-flow solver, not EPANET itself).
- IES single-supply system ventilation parameters: https://help.iesve.com/ve2021/system_parameters_tab.htm (ASHRAE 62.1 system air fraction and critical zone efficiency, using entered adopted design rates).
- Fire pump numerical selection context: https://aspe.org/pipeline/engineering-considerations-for-stationary-fire-pump-installations/ (actual approved criteria and manufacturer's curve must be entered).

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
4. Preserve existing project data, security, debug signing and test checks. Only after engineering source review is complete, use engineering_review_complete=true. An explicitly authorized preliminary device-test build may instead use debug_test_authorized=true or a specifically authorized push commit with the [authorized-debug-test-apk] marker. Ordinary pushes remain source-validation only; both build paths must pass analyzer and tests before compiling. Verify the actual APK artifact and use preliminary outputs for testing, not installation design approval.
