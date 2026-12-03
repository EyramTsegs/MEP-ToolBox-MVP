import 'package:flutter/material.dart';
import '../utils/field_calculators.dart';
import 'field_calculator_screen.dart';
import 'electrical_load_screen.dart';
import 'cable_sizing_screen.dart';
import 'ac_calculator_screen.dart';
import 'lighting_design_screen.dart';
import 'plumbing_sizing_screen.dart';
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
 'BOQ':Icons.receipt_long,
};
final toolCatalog=<ToolEntry>[
 ToolEntry('Electrical','Electrical load','Current and apparent power',Icons.electrical_services,(_)=>const ElectricalLoadScreen()),
 ToolEntry('Electrical','Cable voltage drop','Trial conductor screening',Icons.cable,(_)=>const CableSizingScreen()),
 ToolEntry('Mechanical','Air conditioning','Preliminary cooling capacity',Icons.ac_unit,(_)=>const AcCalculatorScreen()),
 ToolEntry('Lighting','Indoor lighting','Lumen method',Icons.lightbulb_outline,(_)=>const LightingDesignScreen()),
 ToolEntry('Plumbing','Fixture flow and bore','Preliminary water demand',Icons.plumbing,(_)=>const PlumbingSizingScreen()),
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
 ToolEntry('Mechanical','Ventilation airflow','Air changes per hour',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Ventilation airflow','Q = area × height × ACH','Enter a verified target ACH; this does not establish minimum code ventilation.',
 const [FieldInput('a','Floor area','m²',''),FieldInput('h','Room height','m','2.7'),FieldInput('ach','Target air changes','1/h','')],
 const [FieldOutput('volume','Room volume','m³'),FieldOutput('flow','Airflow','m³/h'),FieldOutput('litres','Airflow','L/s')],
 (v)=>FieldCalculators.ventilation(v['a']!,v['h']!,v['ach']!)))),
 ToolEntry('Mechanical','Duct area and diameter','Airflow and velocity',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Duct area and diameter','A = Q / (3600 × v); d = √(4A/π)','Geometric estimate only; verify pressure drop, noise and actual duct selection.',
 const [FieldInput('q','Airflow','m³/h',''),FieldInput('v','Target velocity','m/s','')],
 const [FieldOutput('area','Cross-section','m²'),FieldOutput('diameter','Equivalent circular diameter','mm')],
 (v)=>FieldCalculators.duct(v['q']!,v['v']!)))),
 ToolEntry('Plumbing','Water storage','Daily demand and storage period',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Water storage','V = people × demand × days × (1 + reserve/100)','Enter verified demand. Excludes fire storage, dead volume and peak-flow checks.',
 const [FieldInput('p','Occupants','people',''),FieldInput('q','Demand per person','L/day',''),FieldInput('d','Storage duration','days','1'),FieldInput('r','Reserve allowance','%','10')],
 const [FieldOutput('daily','Daily demand','L'),FieldOutput('litres','Usable storage','L'),FieldOutput('volume','Usable storage','m³')],
 (v)=>FieldCalculators.storage(v['p']!,v['q']!,v['d']!,v['r']!)))),
 ToolEntry('Plumbing','Pump power','Hydraulic and input power',Icons.calculate,(_)=>FieldCalculatorScreen(tool:FieldTool(
 'Pump power','P = ρgQH; input = P / efficiency','Water density 1000 kg/m³; enter total dynamic head and combined pump/motor efficiency. Not a pump selection.',
 const [FieldInput('q','Water flow','L/s',''),FieldInput('h','Total dynamic head','m',''),FieldInput('e','Combined efficiency','%','')],
 const [FieldOutput('hydraulic','Hydraulic power','kW'),FieldOutput('input','Estimated input','kW')],
 (v)=>FieldCalculators.pump(v['q']!,v['h']!,v['e']!)))),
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
];
