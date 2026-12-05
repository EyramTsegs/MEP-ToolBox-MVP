import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/equipment_selection.dart';
void main(){
 test('larger feeders and aluminium XLPE are supported with actual conditions',(){
  final r=selectCable(current:100,length:10,voltage:400,pf:0.9,method:'B2',temperature:30,circuits:1,dropLimit:3,minArea:16,material:'Aluminium',insulation:'XLPE',terminals90:true);
  expect(r['areaMm2'],35);
  expect(r['breakerA'],100);
  expect(r['referenceA'],103);
 });
 test('underground selection applies ground temperature and soil factor',(){
  final r=selectCable(current:32,length:10,voltage:230,pf:1,method:'D1',temperature:35,circuits:1,dropLimit:3,minArea:1.5,soilResistivity:3);
  expect(r['areaMm2'],6);
  expect(r['soilFactor'],0.96);
  expect(r['correctedA'],closeTo(37.0944,0.001));
 });
 test('90 degree ratings require compatible terminals',(){
  final r=selectCable(current:40,length:5,voltage:230,pf:1,method:'B1',temperature:30,circuits:1,dropLimit:3,minArea:1.5,insulation:'XLPE');
  expect(r['ratingBasis'],'PVC');
  expect(r['areaMm2'],6);
 });

 test('cable selection increases conductor for grouping and temperature',(){
  final r=selectCable(current:30,length:10,voltage:230,pf:1,method:'B1',temperature:40,circuits:2,dropLimit:3,minArea:1.5);
  expect(r['areaMm2'],10);
  expect(r['breakerA'],32);
  expect(r['correctedA'],closeTo(39.672,0.001));
  expect(r['breakingCapacityChecked'],false);
 });
 test('cable selection rejects out-of-range loads and insufficient breaking rating',(){
  expect(()=>selectCable(current:700,length:10,voltage:230,pf:1,method:'B1',temperature:30,circuits:1,dropLimit:3,minArea:1.5),throwsArgumentError);
  expect(()=>selectCable(current:30,length:10,voltage:230,pf:1,method:'B1',temperature:30,circuits:1,dropLimit:3,minArea:1.5,faultKa:10,breakerKa:6),throwsArgumentError);
 });
 test('generator enforces both rated real power and apparent power',(){
  final r=sizeGenerator(runningKw:10,loadPf:1,ratedPf:0.8,loadingPercent:80,reservePercent:0,siteFactor:1,extraStartingKva:0);
  expect(r['minimumContinuousKva'],15.625);
  expect(r['trialKva'],20);
 });
 test('generator includes starting screen and site derating',(){
  final r=sizeGenerator(runningKw:10,loadPf:0.8,ratedPf:0.8,loadingPercent:80,reservePercent:20,siteFactor:0.8,extraStartingKva:15);
  expect(r['startingScreenKva'],37.5);
  expect(r['trialKva'],40);
 });
}
