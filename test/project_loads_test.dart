import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/models/models.dart';
import 'package:mep_toolbox/utils/project_loads.dart';
CalculationRecord record(String type,Map<String,dynamic> output)=>CalculationRecord(id:'r',projectId:'p',type:type,inputJson:'{}',outputJson:jsonEncode(output),createdAt:DateTime(2026));
void main(){
 test('imports electrical power but never cooling output',(){
  expect(projectElectricalKw(record('lighting',{'estimatedWattage':1500})),1.5);
  expect(projectElectricalKw(record('ac',{'coolingLoadKw':4})),isNull);
  expect(projectElectricalKw(record('ac',{'electricalInputKw':1.2,'coolingLoadKw':4})),1.2);
  expect(projectElectricalKw(record('electrical',{'totalLoadKw':7})),7);
 });
}
