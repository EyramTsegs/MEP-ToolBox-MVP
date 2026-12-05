import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/fire_hydraulics.dart';
void main(){
 test('actual upstream sprinkler discharge increases with pressure',(){
  final r=sprinklerLine(heads:const [SprinklerNode('A',80,80,1,10,50,0,0.045,1),SprinklerNode('B',80,80,1,10,32,0,0.045,1)],additionalLpm:50,durationMin:60,usablePercent:80,maxVelocity:10);
  final heads=r['heads'] as List;
  expect(heads[1]['dischargeLpm'],closeTo(80,0.001));
  expect(heads[0]['dischargeLpm'],greaterThan(80));
  expect(r['totalLpm'],greaterThan(210));
  expect(r['grossStorageM3'],closeTo((r['totalLpm'] as double)*60/800,0.001));
 });
 test('rejects too low a velocity limit',(){
  expect(()=>sprinklerLine(heads:const [SprinklerNode('A',80,80,1,10,25,0,0.045,0)],additionalLpm:0,durationMin:60,usablePercent:100,maxVelocity:0.1),throwsArgumentError);
 });
}
