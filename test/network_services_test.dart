import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/network_services.dart';
void main(){
 test('drainage combines branches, prevents downstream reduction, derives inverts',(){
  final r=drainageNetwork(const [DrainSegment('Main',-1,0,10,1,75),DrainSegment('A',0,1,5,2,75),DrainSegment('B',0,2,8,1,100)],[75,100,125,150,200],roughness:0.011,maxFill:50,minVelocity:0,maxVelocity:5,outletInvert:10);
  final s=r['segments'] as List;
  expect(r['outletFlowLs'],3);
  expect(s[0]['boreMm'],greaterThanOrEqualTo(s[2]['boreMm']));
  expect(s[1]['downstreamInvertM'],closeTo(10.1,1e-8));
  expect(s[1]['upstreamInvertM'],closeTo(10.2,1e-8));
  expect(s.every((v)=>v['fillPercent']<=50),true);
 });
 test('rejects disconnected gravity network and impossible depth',(){
  expect(()=>drainageNetwork(const [DrainSegment('Main',-1,1,10,1,50),DrainSegment('B',-1,1,10,1,50)],[50],roughness:0.011,maxFill:50,minVelocity:0,maxVelocity:5,outletInvert:0),throwsArgumentError);
  expect(()=>drainageNetwork(const [DrainSegment('Main',-1,100,10,1,50)],[50],roughness:0.011,maxFill:50,minVelocity:0,maxVelocity:5,outletInvert:0),throwsArgumentError);
 });
 test('ventilation keeps independent supply and exhaust separate',(){
  final r=zoneVentilation(const [VentZone(name:'Office',system:'Outdoor supply',method:'People and area',people:10,area:50,perPerson:5,perArea:0.3),VentZone(name:'Toilet',system:'Exhaust',method:'Air changes',area:10,height:3,ach:6)]);
  expect(r['outdoorSupplyLs'],65);
  expect(r['exhaustLs'],50);
  expect(r['netSupplyLs'],15);
 });
 test('rejects inappropriate ventilation method',(){
  expect(()=>zoneVentilation(const [VentZone(name:'Exhaust',system:'Exhaust',method:'People and area',people:5,perPerson:10)]),throwsArgumentError);
 });
}
