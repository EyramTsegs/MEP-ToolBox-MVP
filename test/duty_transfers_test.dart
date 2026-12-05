import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/models/models.dart';
import 'package:mep_toolbox/utils/duty_transfers.dart';
CalculationRecord record(String type,Map<String,dynamic> values)=>CalculationRecord(id:'c',projectId:'p',type:type,inputJson:'{}',outputJson:jsonEncode(values),createdAt:DateTime.utc(2026));
void main(){
 test('separate outdoor air, exhaust and zone duty options',(){
  final r=record('Multi-zone ventilation',{'outdoorSupplyM3h':360,'exhaustM3h':180,'zones':[{'name':'Office','system':'Outdoor supply','flowM3h':360}]});
  final choices=dutyTransfers('Duct area and diameter',r);
  expect(choices.map((v)=>v.inputs['q']),[360,180,360]);
  expect(dutyTransfers('Ohm’s law',r),isEmpty);
 });
 test('pump head and network flow remain separate',(){
  final r=record('Water supply network',{'totalFlowLs':1.2,'segments':[{'name':'A','flowLs':1.2,'boreMm':32,'lengthM':10}]});
  expect(dutyTransfers('Pump power',r).single.inputs,{'q':1.2});
  expect(dutyTransfers('Pipe pressure loss',r).single.inputs,{'q':1.2,'d':32,'l':10});
 });
 test('cooling output is never used as UPS electrical demand',(){
  expect(dutyTransfers('UPS battery energy',record('ac',{'coolingLoadBtu':12000})),isEmpty);
  expect(dutyTransfers('Chilled water flow',record('ac',{'coolingLoadKw':3.5})).single.inputs['p'],3.5);
 });
}
