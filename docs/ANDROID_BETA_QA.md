# Android beta acceptance tests

Baseline: 0.9.0-beta.2+3, successful GitHub run 47231916844, artifact 15786383833. CI confirmed analyzer clean, 54 tests passed, APK built and uploaded. Device results are NOT yet recorded. Debug signing is for internal testing only.

## Device setup

Download the artifact, extract the APK, transfer it to a test Android device and install from a trusted file manager. Record device model, Android version, app version, build run and date. Test with airplane mode enabled after installation. Use dummy project/client data only. Do not uninstall an existing data-bearing installation without exporting a backup first.

## Functional acceptance

| ID | Test | Expected outcome | Result |
|---|---|---|---|
| UI-01 | Launch app; visit Home, Tools, Projects, Settings | No crash; navigation visible | Not run |
| UI-02 | Search Ohm; choose Electrical; search nonsense | Correct matches; useful empty state | Not run |
| UI-03 | Rotate phone; increase system font size; test a narrow screen | Inputs, buttons and results usable; no overflow | Not run |
| UI-04 | Enter empty, zero-divisor, negative, nonnumeric and very large values | Errors displayed; no crash or invalid saved result | Not run |
| UI-05 | Calculate, then modify an input | Old result disappears; recalculation required | Not run |
| P-01 | Create project, set client, location, reference, notes | Details persist after restart | Not run |
| P-02 | Save a calculation with building, floor, room and label | Record appears in correct project and is searchable | Not run |
| P-03 | Edit project, duplicate, then delete the duplicate | Original data unchanged; estimate copied independently | Not run |
| B-01 | Add and edit BOQ line, quantity 10 m, material 20, labour 5 GHS | Line amount 250 GHS | Not run |
| B-02 | Add material waste 10%, transport 30, overhead 10%, markup 10%, tax 10% | Total 399.30 GHS | Not run |
| B-03 | Save reusable price; add to estimate; change library rate | Saved estimate retains rate snapshot | Not run |
| B-04 | Import saved lighting and AC results | Draft quantities editable; no automatic claim of verified specifications | Not run |
| E-01 | Export PDF, CSV and XLSX; open files offline | Correct totals, labels and numeric columns; no broken characters for supported glyphs | Not run |
| E-02 | Export project calculation report using company profile | Correct client details, calculation location and assumptions | Not run |
| D-01 | Export JSON backup; restore it | Independent project copies, calculations, estimates and rates; original unchanged | Not run |
| D-02 | Attempt restore of malformed JSON | Rejected without changes to original data | Not run |
| D-03 | Restart app and confirm all records remain | Local persistence intact | Not run |
| D-04 | Upgrade a test installation with older SQLite data, after backup | Data retained; schema migration works | Not run |

## Calculator screening cases

These reference examples test arithmetic and stated assumptions, not engineering-code compliance. All tools must display meaningful units and assumptions; compare displayed results within rounding tolerance.

| Tool | Input | Expected |
|---|---|---|
| Electrical load | Lighting 2300 W, all other loads zero, 230 V, PF 1 | 10 A, 2.3 kW |
| Cable voltage drop | 10 A, 20 m one-way, 2.5 mm² Cu, 230 V | 2.76 V, 1.20% |
| Indoor lighting | 20 m², 500 lux, 2500 lm, UF/MF 0.8 | 7 fittings |
| Fixture flow and bore | 4 basins, 0.1 L/s each, velocity 1.5 m/s | 0.40 L/s, 18.4 mm theoretical bore |
| Air conditioning | 20 m², 2.7 m, 0 occupants, no sun, low equipment | 16,500 BTU/h, trial 18,000 BTU/h unit |
| Ohm's law | 12 V, 6 ohm | 2 A, 24 W |
| Energy and cost | 2 kW, 5 h/day, 30 days, 1.5 GHS/kWh | 300 kWh, 450 GHS |
| Ventilation airflow | 20 m², 3 m height, 6 ACH | 360 m³/h |
| Duct area and diameter | 720 m³/h, 2 m/s | 0.1 m², 356.8 mm |
| Water storage | 5 people, 100 L/day each, 2 days, 10% reserve | 1100 L |
| Pump power | 10 L/s, 20 m, 80% | 1.961 kW hydraulic, 2.452 kW input |
| Pipe flow velocity | 1 L/s, 25 mm bore | 2.037 m/s |
| Cooling capacity converter | 12000 BTU/h | 1 TR, 3.517 kW |
| Generator capacity | 80 kW, PF 0.8, 80% loading | 125 kVA minimum steady-state rating |
| Transformer capacity | 80 kW, PF 0.8, 80% loading | 125 kVA minimum |
| Power factor correction | 100 kW, 0.8 to 1.0 | 75 kvar |
| UPS battery energy | 2 kW, 2 h, 48 V, 100% efficiency and usable, 20% reserve | 100 Ah |
| Three-phase load balance | 10, 20, 30 A | 20 A average, 50% maximum deviation |
| Cable derating | 100 A reference, 80%, 75%, 100%, design 50 A | 60 A corrected, 10 A margin |
| Breaker loading check | Ib 20 A, In 25 A, Iz 24 A | Screen fails |
| Pipe pressure loss | 1 L/s, 25 mm, 10 m, f 0.02, K 2 | 2.037 m/s, approximately 20.75 kPa |
| Pump total head | 10 m lift, 5 m loss, 98.0665 kPa outlet, 0 inlet | 25 m |
| Water heater energy | 100 L, 30 K, 1 h, 100% | 3.488 kWh, 3.488 kW |
| Chilled water flow | 41.86 kW, 5 K | 2 L/s |
| Duct pressure loss | 3600 m³/h, 0.5 m², 500 mm, 10 m, f 0.02, K 1, density 1.2 | 3.36 Pa |
| Fan input power | 3600 m³/h, 500 Pa, 50% | 1 kW |
| Lighting energy cost | 10 fittings, 20 W, 5 h/day, 10 days, 2 GHS/kWh | 20 GHS |
| Outdoor lumen estimate | 100 m², 20 lux, 1000 lm, 50% UF, 80% MF | 5 trial fittings |
| Material take-off | 10 m/run, 2 runs, 10% waste, 6 m pack | 24 m purchase, 4 packs |
| Drainage gradient | 10 m, 100 mm fall | 1% |
| AC operating energy | 6 kW delivered, COP 3, 8 h/day, 30 days, 1 GHS/kWh | 480 kWh |
| Fire water demand | Verified 5 L/min/m², 100 m², 50 L/min additional | 550 L/min |
| Fire water storage | Verified 500 L/min, 60 min, 25% unusable | 40 m³ gross |
| Fire pump power check | Verified 600 L/min, 20 m, 80% | 2.452 kW input |
| Extinguisher inventory | 5 required, 3 installed | 2 shortfall |
| Pressure converter | 100 kPa | 1 bar, approx. 14.504 psi |

## Release gate

Record each failure with device, build, steps to reproduce, expected/actual results and screenshot without client data. Classify blockers (crash, data loss, incorrect calculation, invalid estimate, export failure), major usability issues and minor visual issues. Fix blockers and retest before production signing. Independent engineering review and production key management remain mandatory for release.
