import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/fire_network.dart';
void main(){
 test('single sprinkler agrees with independent Hazen-Williams pressure calculation',(){
  final r=fireNetwork(nodes:const [FireNode('A',0,80,80,1)],links:const [FireLink(0,1,10,50,120)],supplyElevation:0,maxSupplyBar:5,maxVelocity:10,additionalLpm:0,durationMin:60,usablePercent:100);
  final expected=1+0.0981*10.67*10*math.pow(80/60000,1.852)/(math.pow(120,1.852)*math.pow(0.05,4.87));
  expect(r['inletBar'],closeTo(expected,0.00001));
  expect(r['maxEnergyResidualM'],lessThan(1e-7));
 });
 test('asymmetric loop converges without forcing equal pipe flows',(){
  final r=fireNetwork(nodes:const [FireNode('Junction',0,0,0,0),FireNode('A',3,80,80,1),FireNode('B',5,100,100,1)],links:const [FireLink(0,1,40,65,120),FireLink(1,2,20,40,120),FireLink(1,3,30,50,120),FireLink(2,3,10,40,120)],supplyElevation:0,maxSupplyBar:5,maxVelocity:10,additionalLpm:0,durationMin:60,usablePercent:100);
  final rows=r['nodes'] as List;
  expect(rows[1]['flowLpm'],greaterThanOrEqualTo(79.9999));
  expect(rows[2]['flowLpm'],greaterThanOrEqualTo(99.9999));
  expect(((r['pipes'] as List).last['flowLpm'] as double).abs(),greaterThan(0.01));
  expect(r['maxContinuityResidualLpm'],lessThan(0.0001));
  expect(r['maxEnergyResidualM'],lessThan(1e-7));
 });
 test('symmetric loop splits demand and conserves water',(){
  final r=fireNetwork(nodes:const [FireNode('A',0,80,80,1),FireNode('B',0,80,80,1)],links:const [FireLink(0,1,10,50,120),FireLink(0,2,10,50,120),FireLink(1,2,10,50,120)],supplyElevation:0,maxSupplyBar:5,maxVelocity:10,additionalLpm:0,durationMin:60,usablePercent:100);
  expect(r['sprinklerFlowLpm'],closeTo(160,0.01));
  expect((r['pipes'] as List)[2]['flowLpm'],closeTo(0,0.01));
  expect(r['maxContinuityResidualLpm'],lessThan(0.0001));
  expect(r['inletBar'],greaterThan(1));
 });
 test('rejects disconnected node and insufficient pressure',(){
  expect(()=>fireNetwork(nodes:const [FireNode('A',0,80,80,1),FireNode('B',0,80,80,1)],links:const [FireLink(0,1,10,50,120)],supplyElevation:0,maxSupplyBar:5,maxVelocity:10,additionalLpm:0,durationMin:60,usablePercent:100),throwsArgumentError);
  expect(()=>fireNetwork(nodes:const [FireNode('A',0,80,80,1)],links:const [FireLink(0,1,10,50,120)],supplyElevation:0,maxSupplyBar:0.5,maxVelocity:10,additionalLpm:0,durationMin:60,usablePercent:100),throwsArgumentError);
 });
}
