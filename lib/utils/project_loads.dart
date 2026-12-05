import 'dart:convert';
import '../models/models.dart';
/// Only electrical input power, never cooling output or hydraulic output.
/// Explicit selection prevents automatically double-counting a combined record.
double? projectElectricalKw(CalculationRecord record,{bool electricalOnly=false}){
 try{
  final o=jsonDecode(record.outputJson) as Map;
  dynamic v;
  switch(record.type){
   case 'electrical':v=o['totalLoadKw'];break;
   case 'lighting':if(!electricalOnly&&o['estimatedWattage'] is num)v=(o['estimatedWattage'] as num)/1000;break;
   case 'ac':if(!electricalOnly)v=o['electricalInputKw'];break;
   case 'Pump power':if(!electricalOnly)v=o['Electrical input (kW)'];break;
   case 'Fan input power':if(!electricalOnly)v=o['Input power (kW)'];break;
   case 'Water heater energy':if(!electricalOnly)v=o['Average input power (kW)'];break;
   case 'AC operating energy':if(!electricalOnly)v=o['Estimated input (kW)'];break;
  }
  return v is num&&v.isFinite&&v>=0?v.toDouble():null;
 }catch(_){return null;}
}
