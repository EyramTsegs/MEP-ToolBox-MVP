import 'package:flutter/material.dart';
import '../utils/field_calculators.dart';
import '../utils/advanced_calculators.dart';
import '../utils/design_selections.dart';
import '../utils/service_design.dart';
import 'ventilation_design_screen.dart';
import 'network_services_screen.dart';
import 'field_calculator_screen.dart';
import 'building_summary_screen.dart';
import 'electrical_load_screen.dart';
import 'electrical_design_screen.dart';
import 'cable_sizing_screen.dart';
import 'automatic_cable_screen.dart';
import 'generator_capacity_screen.dart';
import 'ac_calculator_screen.dart';
import 'lighting_design_screen.dart';
import 'plumbing_sizing_screen.dart';
import 'water_network_screen.dart';
import 'sprinkler_line_screen.dart';
import 'fire_network_screen.dart';
import 'fire_pump_screen.dart';
import 'pump_selection_screen.dart';
import 'boq_generator_screen.dart';

class ToolEntry {
 final String category,title,subtitle;
 final IconData icon;
 final WidgetBuilder builder;
 ToolEntry(this.category,this.title,this.subtitle,this.icon,this.builder);
}
const categories=<String,IconData>{
 'Electrical':Icons.electrical_services,
 'Mechanical':Icons.ac_unit,
 'Plumbing':Icons.plumbing,
 'Lighting':Icons.lightbulb_outline,
 'Conversions':Icons.swap_horiz,
 'Fire protection':Icons.local_fire_department,
 'Site tools':Icons.straighten,
 'BOQ':Icons.receipt_long,
};
final toolCatalog=<ToolEntry>[
 ToolEntry('Site tools','Building MEP summary','Consolidate saved room calculations',Icons.apartment,(_)=>const BuildingSummaryScreen()),
 ToolEntry('Electrical','Electrical load','Detailed room, circuit, phase and DB schedules',Icons.electrical_services,(_)=>const ElectricalDesignScreen()),
 ToolEntry('Electrical','Distribution board and circuit sizing','Shared detailed electrical design',Icons.account_tree,(_)=>const ElectricalDesignScreen()),
 ToolEntry('Electrical','Quick electrical load','Known total or simplified load list',Icons.calculate,(_)=>const ElectricalLoadScreen()),
 ToolEntry('Electrical','Automatic cable selection','Ampacity, derating and breaker screening',Icons.cable,(_)=>const AutomaticCableScreen()),
 ToolEntry('Electrical','Cable voltage drop','Trial conductor screening',Icons.cable,(_)=>const CableSizingScreen()),
 ToolEntry('Mechanical','Air conditioning','Preliminary cooling capacity',Icons.ac_unit,(_)=>const AcCalculatorScreen()),
 ToolEntry('Lighting','Indoor lighting','Lumen method',Icons.lightbulb_outline,(_)=>const LightingDesignScreen()),
 ToolEntry('Plumbing','Water supply network','Automatic branched pipe sizing',Icons.account_tree,(_)=>const WaterNetworkScreen()),
 ToolEntry('Plumbing','Water supply pipe sizing','Fixture schedule, velocity and pressure',Icons.plumbing,(_)=>const PlumbingSizingScreen()),
 ToolEntry('BOQ','BOQ generator','Material schedule and exports',Icons.receipt_long,(_)=>const BoqGeneratorScreen()),
 ToolEntry('Electrical','Ohm’s law','DC / purely resistive circuit',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Ohm’s law','I = V / R; P = V² / R','Use DC or a purely resistive load. Does not include AC reactance.',
 const [FieldInput('v','Voltage','V','230'),FieldInput('r','Resistance','Ω','')],
 const [FieldOutput('current','Current','A'),FieldOutput('power','Power','W')],
 (v)=>FieldCalculators.ohmsLaw(v['v']!,v['r']!)))),
 ToolEntry('Electrical','Energy and cost','Estimate operating electricity cost',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Energy and cost','E = P × hours × days; cost = E × tariff','Constant real power; excludes fixed charges, levies and tiered tariffs.',
 const [FieldInput('kw','Real power','kW',''),FieldInput('h','Hours per day','h','8'),FieldInput('d','Number of days','days','30'),FieldInput('rate','Energy tariff','GH₵/kWh','')],
 const [FieldOutput('daily','Daily energy','kWh'),FieldOutput('energy','Period energy','kWh'),FieldOutput('cost','Estimated cost','GH₵')],
 (v)=>FieldCalculators.energy(v['kw']!,v['h']!,v['d']!,v['rate']!)))),
 ToolEntry('Mechanical','Multi-zone ventilation','Outdoor supply and exhaust schedules',Icons.air,(_)=>const NetworkServicesScreen(drainage:false)),
 ToolEntry('Mechanical','Ventilation airflow','Occupancy, air changes or known flow',Icons.calculate,(_)=>const VentilationDesignScreen()),
 ToolEntry('Mechanical','Duct area and diameter','Round duct sizing and trial velocity',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Duct area and diameter','A = Q / (3600 × v); d = √(4A/π)','Trial round duct diameter is from an illustrative commercial series. Enter 0 to use the automatic trial size, or your actual proposed internal diameter; pressure loss, acoustic limits, and fittings remain separate.',
 const [FieldInput('q','Airflow','m³/h'),FieldInput('v','Maximum target velocity','m/s'),FieldInput('d','Actual trial internal diameter (0 = auto)','mm','0')],
 const [FieldOutput('area','Minimum cross-section','m²'),FieldOutput('diameter','Minimum circular diameter','mm'),FieldOutput('trialDiameter','Next example round duct size','mm'),FieldOutput('selectedDiameter','Selected internal diameter','mm'),FieldOutput('actualVelocity','Selected duct velocity','m/s'),FieldOutput('velocityPass','Selected duct meets target (1/0)','')],
 (v)=>DesignSelections.duct(v['q']!,v['v']!,v['d']!)))),
 ToolEntry('Plumbing','Water storage','Daily demand and commercial tank count',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Water storage','Usable V = people × demand × days × (1 + reserve/100); gross V = usable / usable fraction; tanks = ceil(gross / nominal size)','Enter verified consumption and usable tank fraction; enter 0 for automatic example tank sizing or enter your supplier tank size. Excludes fire storage and peak-flow checks.',
 const [FieldInput('p','Occupants','people'),FieldInput('q','Demand per person','L/day'),FieldInput('d','Storage duration','days','1'),FieldInput('r','Reserve allowance','%','10'),FieldInput('u','Usable tank fraction','%'),FieldInput('t','Nominal capacity per tank (0 = auto)','L','0')],
 const [FieldOutput('daily','Daily demand','L'),FieldOutput('litres','Usable storage','L'),FieldOutput('volume','Usable storage','m³'),FieldOutput('gross','Minimum gross storage','L'),FieldOutput('tankSize','Selected nominal tank size','L'),FieldOutput('tankCount','Required tank count','No.'),FieldOutput('selectedTotal','Selected nominal capacity','L')],
 (v)=>DesignSelections.tank(v['p']!,v['q']!,v['d']!,v['r']!,v['u']!,v['t']!)))),
 ToolEntry('Plumbing','Manufacturer pump selection','Compare sourced curves against system duty',Icons.water,(_)=>const PumpSelectionScreen()),
 ToolEntry('Plumbing','Pump power','Pump duty and motor rating',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Pump power','P hydraulic = ρgQH; shaft = hydraulic / pump efficiency; electrical input = shaft / motor efficiency','Water density 1000 kg/m³. Enter total dynamic head, actual pump and motor efficiencies and shaft reserve. Trial motor series is illustrative. Confirm pump curve, NPSH, operating range and motor duty.',
 const [FieldInput('q','Water flow','L/s'),FieldInput('h','Total dynamic head','m'),FieldInput('p','Pump efficiency','%'),FieldInput('m','Motor efficiency','%'),FieldInput('r','Motor shaft reserve','%','0')],
 const [FieldOutput('flowM3h','Pump duty flow','m³/h'),FieldOutput('head','Pump duty head','m'),FieldOutput('hydraulic','Hydraulic power','kW'),FieldOutput('shaft','Required shaft power','kW'),FieldOutput('input','Electrical input','kW'),FieldOutput('motorKw','Trial motor shaft rating','kW'),FieldOutput('motorHp','Equivalent mechanical horsepower','HP')],
 (v)=>DesignSelections.pump(v['q']!,v['h']!,v['p']!,v['m']!,v['r']!)))),
 ToolEntry('Plumbing','Pipe flow velocity','Flow through an actual internal bore',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Pipe flow velocity','A = πd²/4; v = Q/A','Enter actual internal diameter, not nominal size. Does not calculate pressure loss.',
 const [FieldInput('q','Water flow','L/s',''),FieldInput('d','Internal bore','mm','')],
 const [FieldOutput('area','Cross-section','m²'),FieldOutput('velocity','Water velocity','m/s')],
 (v)=>FieldCalculators.pipe(v['q']!,v['d']!)))),
 ToolEntry('Conversions','Cooling capacity converter','BTU/h, kW and refrigeration tons',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Cooling capacity converter','1 TR = 12,000 BTU/h; 1 kW ≈ 3412.14 BTU/h','Converts cooling capacity, not electrical input power.',
 const [FieldInput('b','Cooling capacity','BTU/h','12000')],
 const [FieldOutput('kw','Cooling capacity','kW'),FieldOutput('tons','Refrigeration tons','TR')],
 (v)=>FieldCalculators.cooling(v['b']!)))),

 ToolEntry('Electrical','Generator capacity','Known load, room schedule or project loads',Icons.calculate,(_)=>const GeneratorCapacityScreen()),
 ToolEntry('Electrical','Transformer capacity','Demand, reserve and trial transformer rating',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Transformer capacity','kVA = design kW × (1 + reserve/100) / PF / permitted loading / derating','Enter simultaneous demand, verified site derating and permitted loading. Trial catalogue is illustrative; verify voltage ratio, harmonics, inrush, impedance and fault duty.',
 const [FieldInput('kw','Design load','kW'),FieldInput('pf','Power factor','0–1','0.9'),FieldInput('u','Permitted loading','%','80'),FieldInput('r','Future load allowance','%','0'),FieldInput('d','Site capacity factor','%','100')],
 const [FieldOutput('load','Apparent design load','kVA'),FieldOutput('kvaRating','Minimum nominal rating','kVA'),FieldOutput('trial','Trial commercial rating','kVA')],
 (v)=>DesignSelections.transformer(v['kw']!,v['pf']!,v['u']!,v['r']!,v['d']!)))),
 ToolEntry('Electrical','Power factor correction','Reactive power estimate',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Power factor correction','Qc = P × [tan(acos(PF1)) − tan(acos(PF2))]','Assumes sinusoidal lagging loads. Verify harmonics, resonance, switching and utility requirements before choosing capacitors.',
 const [FieldInput('kw','Real power','kW'),FieldInput('a','Existing PF','0–1','0.8'),FieldInput('b','Target PF','0–1','0.95')],
 const [FieldOutput('kvar','Reactive compensation','kvar'),FieldOutput('before','Existing demand','kVA'),FieldOutput('after','Target demand','kVA')],
 (v)=>AdvancedCalculators.powerFactor(v['kw']!,v['a']!,v['b']!)))),
 ToolEntry('Electrical','UPS battery energy','UPS rating and battery energy',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'UPS battery energy','UPS kVA must meet load kVA and rated kW; battery energy = P × t × reserve / efficiency / usable fraction','Trial UPS rating is illustrative. Verify battery voltage compatibility, discharge-rate curves, ageing, temperature, surge, topology and protective devices.',
 const [FieldInput('kw','AC real power','kW'),FieldInput('h','Backup duration','h'),FieldInput('v','Nominal battery voltage','V'),FieldInput('e','Overall efficiency','%','90'),FieldInput('u','Usable energy fraction','%','80'),FieldInput('r','Reserve markup','%','10'),FieldInput('p','Load power factor','0–1'),FieldInput('f','UPS rated power factor','0–1'),FieldInput('l','Permitted loading','%','80')],
 const [FieldOutput('loadEnergy','Load energy','kWh'),FieldOutput('nominalEnergy','Nominal energy','kWh'),FieldOutput('capacityAh','Nominal capacity','Ah'),FieldOutput('upsKva','Minimum UPS rating','kVA'),FieldOutput('trialKva','Trial commercial UPS rating','kVA'),FieldOutput('trialKw','Trial rated output power','kW')],
 (v)=>DesignSelections.ups(v['kw']!,v['h']!,v['v']!,v['e']!,v['u']!,v['r']!,v['p']!,v['f']!,v['l']!)))),
 ToolEntry('Electrical','Three-phase load balance','Current deviation screening',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Three-phase load balance','Average = (I1 + I2 + I3)/3; deviation = max |I − average| / average × 100','Use simultaneous phase-current measurements. This is not voltage unbalance or neutral-current analysis.',
 const [FieldInput('a','Phase L1','A'),FieldInput('b','Phase L2','A'),FieldInput('c','Phase L3','A')],
 const [FieldOutput('total','Sum of phase currents','A'),FieldOutput('average','Average current','A'),FieldOutput('maxDeviation','Maximum deviation','%')],
 (v)=>AdvancedCalculators.phaseBalance(v['a']!,v['b']!,v['c']!)))),
 ToolEntry('Electrical','Cable derating check','Apply verified correction factors',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Cable derating check','Iz = reference ampacity × temperature × grouping × other factors','Use verified cable-table ampacity and applicable combined factors. Enter factors as percentages, not code defaults. Does not select a cable.',
 const [FieldInput('r','Reference ampacity','A'),FieldInput('t','Temperature factor','%','100'),FieldInput('g','Grouping factor','%','100'),FieldInput('o','Other combined factor','%','100'),FieldInput('i','Design current','A')],
 const [FieldOutput('derated','Corrected ampacity','A'),FieldOutput('margin','Remaining current margin','A'),FieldOutput('loading','Loading','%')],
 (v)=>AdvancedCalculators.cableCapacity(v['r']!,v['t']!,v['g']!,v['o']!,v['i']!)))),
 ToolEntry('Electrical','Breaker loading check','Basic current coordination',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Breaker loading check','Check Ib ≤ In ≤ Iz','Screening only; 1 means this inequality holds, 0 means it fails. Verify fault rating, disconnection, overload characteristics, inrush and applicable rules separately.',
 const [FieldInput('i','Design current Ib','A'),FieldInput('n','Trial breaker rating In','A'),FieldInput('z','Verified cable ampacity Iz','A')],
 const [FieldOutput('loadMargin','Breaker minus load','A'),FieldOutput('cableMargin','Cable minus breaker','A'),FieldOutput('screenPass','Inequality holds (1/0)','')],
 (v)=>AdvancedCalculators.breakerCheck(v['i']!,v['n']!,v['z']!)))),
 ToolEntry('Plumbing','Pipe pressure loss','Darcy–Weisbach and minor losses',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Pipe pressure loss','h = (fL/D + ΣK) × v²/(2g); Δp = ρgh','Water density 1000 kg/m³. Enter verified Darcy friction factor, actual internal bore and fittings loss coefficients.',
 const [FieldInput('q','Flow','L/s'),FieldInput('d','Internal bore','mm'),FieldInput('l','Pipe length','m'),FieldInput('f','Darcy friction factor',''),FieldInput('k','Sum of minor-loss K','','0')],
 const [FieldOutput('velocity','Velocity','m/s'),FieldOutput('head','Head loss','m'),FieldOutput('pressure','Pressure loss','kPa')],
 (v)=>AdvancedCalculators.pipeLoss(v['q']!,v['d']!,v['l']!,v['f']!,v['k']!)))),
 ToolEntry('Plumbing','Pump total head','Static lift and pressure difference',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Pump total head','H = lift + losses + (outlet − inlet pressure)/ρg','For water, positive elevation lift, consistent gauge pressure references. Negative result means no positive head required by these inputs; verify suction conditions and NPSH.',
 const [FieldInput('l','Static elevation rise','m'),FieldInput('f','Total friction and velocity head allowance','m'),FieldInput('o','Required outlet gauge pressure','kPa'),FieldInput('i','Available inlet gauge pressure','kPa','0')],
 const [FieldOutput('head','Calculated total head','m'),FieldOutput('pressure','Equivalent pressure','kPa')],
 (v)=>AdvancedCalculators.pumpHead(v['l']!,v['f']!,v['o']!,v['i']!)))),
 ToolEntry('Plumbing','Water heater energy','Storage heating and recovery power',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Water heater energy','E = mass × cp × temperature rise; input = E / efficiency','Water only, density 1 kg/L, cp 4.186 kJ/kg·K. Excludes standing and pipe losses unless accounted for in efficiency.',
 const [FieldInput('v','Water volume','L'),FieldInput('t','Temperature rise','K'),FieldInput('h','Recovery time','h'),FieldInput('e','Heating efficiency','%','90')],
 const [FieldOutput('thermal','Useful thermal energy','kWh'),FieldOutput('input','Input energy','kWh'),FieldOutput('power','Average input power','kW')],
 (v)=>AdvancedCalculators.heater(v['v']!,v['t']!,v['h']!,v['e']!)))),
 ToolEntry('Mechanical','Chilled water flow','Water flow for cooling load',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Chilled water flow','Q = cooling kW / (4.186 × ΔT)','Water only, approximately 1000 kg/m³. Glycol mixtures require different properties.',
 const [FieldInput('p','Cooling load','kW'),FieldInput('t','Water temperature difference','K','5')],
 const [FieldOutput('litres','Water flow','L/s'),FieldOutput('volume','Water flow','m³/h')],
 (v)=>AdvancedCalculators.chilledWater(v['p']!,v['t']!)))),
 ToolEntry('Mechanical','Duct pressure loss','Friction and fittings estimate',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Duct pressure loss','Δp = (fL/Dh + ΣK) × ρv²/2','Enter verified Darcy friction factor, hydraulic diameter, cross-section, air density and fitting coefficients; excludes other equipment losses.',
 const [FieldInput('q','Airflow','m³/h'),FieldInput('a','Cross-sectional area','m²'),FieldInput('d','Hydraulic diameter','mm'),FieldInput('l','Duct length','m'),FieldInput('f','Darcy friction factor',''),FieldInput('k','Sum of fitting K','','0'),FieldInput('r','Air density','kg/m³','1.2')],
 const [FieldOutput('velocity','Velocity','m/s'),FieldOutput('pressure','Pressure loss','Pa')],
 (v)=>AdvancedCalculators.ductLoss(v['q']!,v['a']!,v['d']!,v['l']!,v['f']!,v['k']!,v['r']!)))),
 ToolEntry('Mechanical','Fan input power','Airflow and pressure power',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Fan input power','P = Q × Δp / efficiency','Enter verified system pressure and combined fan/motor efficiency. Does not select a fan or account for operating curve.',
 const [FieldInput('q','Airflow','m³/h'),FieldInput('p','Pressure rise','Pa'),FieldInput('e','Combined efficiency','%')],
 const [FieldOutput('airPower','Air power','kW'),FieldOutput('inputPower','Input power','kW')],
 (v)=>AdvancedCalculators.fanPower(v['q']!,v['p']!,v['e']!)))),
 ToolEntry('Lighting','Lighting energy cost','Installed wattage and running costs',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Lighting energy cost','P = number × W / 1000; energy = P × hours × days','Assumes constant input wattage; enter effective operating hours and energy tariff.',
 const [FieldInput('n','Number of fittings',''),FieldInput('w','Input watts per fitting','W'),FieldInput('h','Operating hours/day','h','8'),FieldInput('d','Days','days','30'),FieldInput('r','Energy tariff','GH₵/kWh')],
 const [FieldOutput('load','Installed load','kW'),FieldOutput('energy','Period energy','kWh'),FieldOutput('cost','Estimated energy cost','GH₵')],
 (v)=>AdvancedCalculators.lightingEnergy(v['n']!,v['w']!,v['h']!,v['d']!,v['r']!)))),
 ToolEntry('Lighting','Outdoor lumen estimate','Average illuminance screening',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Outdoor lumen estimate','N = ceil(E × area / (lumens × CU × MF))','Very preliminary average-lumen method only. Outdoor uniformity, glare, mounting geometry, spill light and photometry require separate design.',
 const [FieldInput('a','Target area','m²'),FieldInput('e','Target average illuminance','lux'),FieldInput('l','Luminaire output','lm'),FieldInput('u','Utilisation factor','%'),FieldInput('m','Maintenance factor','%')],
 const [FieldOutput('count','Trial number of fittings','No.'),FieldOutput('initialLumens','Initial emitted lumens','lm')],
 (v)=>AdvancedCalculators.outdoorLighting(v['a']!,v['e']!,v['l']!,v['u']!,v['m']!)))),
 ToolEntry('Site tools','Material take-off','Runs, wastage and purchase packs',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Material take-off','Net = length × count; gross = net × (1 + waste/100); packs = ceil(gross / pack length)','For equal runs. Does not include cutting optimisation, joint allowance or unusable offcuts.',
 const [FieldInput('l','Length per run','m'),FieldInput('n','Number of runs','No.'),FieldInput('w','Wastage','%','10'),FieldInput('p','Purchase pack length','m')],
 const [FieldOutput('net','Net length','m'),FieldOutput('gross','Length with wastage','m'),FieldOutput('packs','Purchase packs','No.'),FieldOutput('purchase','Purchase length','m')],
 (v)=>AdvancedCalculators.materialQuantity(v['l']!,v['n']!,v['w']!,v['p']!)))),
 ToolEntry('Plumbing','Drainage gradient','Measured fall and run',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Drainage gradient','Slope (%) = fall / length × 100','Geometry only; does not establish allowable drainage slope, hydraulic capacity or venting.',
 const [FieldInput('l','Horizontal run','m'),FieldInput('f','Vertical fall','mm')],
 const [FieldOutput('percent','Gradient','%'),FieldOutput('mmPerM','Fall per metre','mm/m')],
 (v)=>AdvancedCalculators.drainageSlope(v['l']!,v['f']!)))),
 ToolEntry('Plumbing','Gravity drainage network','Connected gravity pipe sizing and invert schedule',Icons.account_tree,(_)=>const NetworkServicesScreen(drainage:true)),
 ToolEntry('Plumbing','Gravity drainage capacity','Partial-flow Manning capacity and pipe bore',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Gravity drainage capacity','Q = A × R^(2/3) × √S / n','Hydraulic capacity screening for steady uniform flow in a circular gravity pipe. Enter verified design discharge, gradient, roughness, maximum depth and minimum permitted internal bore. Trial bore series is illustrative; verify actual supplier bore, traps, venting, gradient and self-cleansing at actual operating flow.',
 const [FieldInput('q','Design discharge','L/s'),FieldInput('s','Gradient','%'),FieldInput('n','Manning roughness n',''),FieldInput('f','Maximum depth as percentage of bore','%'),FieldInput('d','Minimum permitted internal bore','mm'),FieldInput('l','Route length','m')],
 const [FieldOutput('bore','Trial minimum internal bore','mm'),FieldOutput('capacity','Capacity at entered depth','L/s'),FieldOutput('velocityAtDesignDepth','Velocity at entered depth','m/s'),FieldOutput('fall','Required vertical fall','mm')],
 (v)=>drainageCapacity(v['q']!,v['s']!,v['n']!,v['f']!,v['d']!,v['l']!)))),
 ToolEntry('Mechanical','AC operating energy','Cooling COP and electricity cost',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'AC operating energy','Input kW = cooling kW / COP; energy = input × time','Uses constant cooling load and COP; actual inverter performance and weather vary.',
 const [FieldInput('c','Delivered cooling','kW'),FieldInput('p','Operating COP',''),FieldInput('h','Hours/day','h','8'),FieldInput('d','Days','days','30'),FieldInput('r','Energy tariff','GH₵/kWh')],
 const [FieldOutput('input','Estimated input','kW'),FieldOutput('energy','Period energy','kWh'),FieldOutput('cost','Estimated energy cost','GH₵')],
 (v)=>AdvancedCalculators.acEnergy(v['c']!,v['p']!,v['h']!,v['d']!,v['r']!)))),
 ToolEntry('Fire protection','Fire hydraulic network','Branched and looped sprinkler hydraulics',Icons.account_tree,(_)=>const FireNetworkScreen()),
 ToolEntry('Fire protection','Sprinkler line hydraulics','Pressure-dependent branch discharge',Icons.water_drop,(_)=>const SprinklerLineScreen()),
 ToolEntry('Fire protection','Fire water demand','Entered design density and area',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Fire water demand','Flow = density × area + additional flow','Only aggregates externally verified design requirements. Does not establish hazard classification, design density, sprinkler layout or code demand.',
 const [FieldInput('d','Verified design density','L/min/m²'),FieldInput('a','Verified design area','m²'),FieldInput('q','Additional simultaneous flow','L/min','0')],
 const [FieldOutput('sprinkler','Density-area flow','L/min'),FieldOutput('total','Combined design flow','L/min')],
 (v)=>AdvancedCalculators.fireDemand(v['d']!,v['a']!,v['q']!)))),
 ToolEntry('Fire protection','Fire water storage','Entered approved flow and duration',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Fire water storage','Usable m³ = flow × minutes / 1000; gross = usable / usable fraction','Enter independently established design flow and duration; not a compliant tank design. No automatic refill credit.',
 const [FieldInput('q','Verified required flow','L/min'),FieldInput('t','Verified duration','min'),FieldInput('u','Unusable volume fraction','%','0')],
 const [FieldOutput('usable','Usable volume','m³'),FieldOutput('gross','Gross storage volume','m³')],
 (v)=>AdvancedCalculators.fireStorage(v['q']!,v['t']!,v['u']!)))),
 ToolEntry('Fire protection','Fire pump selection','Compare manufacturer duty and curve limits',Icons.water,(_)=>const FirePumpScreen()),
 ToolEntry('Fire protection','Fire pump power check','Hydraulic power at entered duty point',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Fire pump power check','P = ρgQH; input = hydraulic power / efficiency','Arithmetic only. Fire pump selection requires approved hydraulic design, pump curves, driver rating and governing rules.',
 const [FieldInput('q','Verified required flow','L/min'),FieldInput('h','Verified total head','m'),FieldInput('e','Combined efficiency','%')],
 const [FieldOutput('hydraulic','Hydraulic power','kW'),FieldOutput('input','Estimated input power','kW')],
 (v)=>AdvancedCalculators.firePump(v['q']!,v['h']!,v['e']!)))),
 ToolEntry('Fire protection','Extinguisher inventory','Compare approved count with installed count',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Extinguisher inventory','Shortfall = max(required − installed, 0)','Enter a required count from an approved fire plan. Does not establish type, rating, location, travel distance or compliance.',
 const [FieldInput('r','Approved required count','No.'),FieldInput('i','Installed count','No.')],
 const [FieldOutput('shortfall','Shortfall','No.'),FieldOutput('surplus','Surplus','No.')],
 (v)=>AdvancedCalculators.extinguisherInventory(v['r']!,v['i']!)))),
 ToolEntry('Conversions','Pressure converter','Pressure and equivalent water head',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Pressure converter','bar = kPa/100; psi = kPa/6.894757; head = kPa/9.80665','Water head assumes density 1000 kg/m³ and standard gravity.',
 const [FieldInput('p','Pressure','kPa')],
 const [FieldOutput('bar','Pressure','bar'),FieldOutput('psi','Pressure','psi'),FieldOutput('waterHead','Water head','m')],
 (v)=>AdvancedCalculators.pressureConversion(v['p']!)))),
];
