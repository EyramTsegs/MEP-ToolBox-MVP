import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/models/models.dart';
import 'package:mep_toolbox/utils/equipment_load_import.dart';
CalculationRecord record(String type,Map<String,dynamic> o)=>CalculationRecord(id:'source',projectId:'p',type:type,inputJson:'{}',outputJson:jsonEncode(o),createdAt:DateTime.utc(2026));
void main(){
 test('lighting imports each zone with fixture quantity and electrical watts',(){
  final a=equipmentLoads(record('lighting',{'zones':[{'room':'Kitchen','fittingsRequired':6,'wattsPerFitting':12},{'room':'Hall','fittingsRequired':4,'wattsPerFitting':9}]}));
  expect(a.map((i)=>i.quantity),[6,4]);expect(a.first.toItem(1,'C1').connectedW,72);expect(a.first.ref,'source:0');
 });
 test('AC imports established electrical input but never cooling capacity',(){
  final a=equipmentLoads(record('ac',{'zones':[{'room':'A','unitCount':2,'electricalInputKw':3,'coolingLoadKw':10},{'room':'B','unitCount':1,'coolingLoadKw':5}]}));
  expect(a.single.wattsEach,1500);expect(a.single.toItem(1,'C2').connectedW,3000);
 });
}
