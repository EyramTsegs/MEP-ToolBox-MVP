
import 'package:flutter/material.dart';
import '../utils/field_calculators.dart';
import '../utils/service_design.dart';
import 'field_calculator_screen.dart';

class VentilationDesignScreen extends StatelessWidget{
 const VentilationDesignScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Ventilation design')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('Select the method required by the project. Enter applicable outdoor-air rates or air changes from the governing standard. Do not add different methods unless the design requires it.'),
  ListTile(title:const Text('Occupancy and floor area'),subtitle:const Text('Outdoor air based on people and area'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>FieldCalculatorScreen(tool:FieldTool('Ventilation airflow','Q = (P × Rp + A × Ra) / Ez','Single-zone outdoor air only. Enter verified rates and distribution effectiveness; not a multiple-zone system or exhaust calculation.',const [FieldInput('p','Design occupants','people'),FieldInput('a','Floor area','m²'),FieldInput('rp','Outdoor air per person','L/s/person'),FieldInput('ra','Outdoor air per area','L/s/m²'),FieldInput('e','Air distribution effectiveness','','1')],const [FieldOutput('breathingZone','Breathing zone airflow','L/s'),FieldOutput('litres','Required outdoor air','L/s'),FieldOutput('flow','Required outdoor air','m³/h')],(v)=>ventilationDemand(v['p']!,v['a']!,v['rp']!,v['ra']!,v['e']!)))))),
  ListTile(title:const Text('Air changes per hour'),subtitle:const Text('Volume-based ventilation or exhaust'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>FieldCalculatorScreen(tool:FieldTool('Ventilation airflow','Q = area × height × ACH','Enter verified target ACH for the actual application. This does not establish a code minimum.',const [FieldInput('a','Floor area','m²'),FieldInput('h','Room height','m','2.7'),FieldInput('ach','Target air changes','1/h')],const [FieldOutput('volume','Room volume','m³'),FieldOutput('flow','Airflow','m³/h'),FieldOutput('litres','Airflow','L/s')],(v)=>FieldCalculators.ventilation(v['a']!,v['h']!,v['ach']!)))))),
  ListTile(title:const Text('Known design airflow'),subtitle:const Text('Convert the specified flow'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>FieldCalculatorScreen(tool:FieldTool('Ventilation airflow','m³/h = L/s × 3.6','Use actual specified design flow.',const [FieldInput('q','Design airflow','L/s')],const [FieldOutput('litres','Airflow','L/s'),FieldOutput('flow','Airflow','m³/h')],(v){final q=v['q']!;FieldCalculators.check(q,positive:true);return FieldCalculators.result({'litres':q,'flow':q*3.6});}))))),
 ]));
}
