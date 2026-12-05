import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/fire_network.dart';
void main(){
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
