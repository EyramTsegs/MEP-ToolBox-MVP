import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/design_selections.dart';
void main(){
 test('automatic equipment sizes do not need an entered supplier size',(){
  final tank=DesignSelections.tank(5,150,2,10,80,0);
  expect(tank['tankSize'],2500);
  expect(tank['tankCount'],1);
  final duct=DesignSelections.duct(1000,4,0);
  expect(duct['selectedDiameter'],315);
  expect(duct['velocityPass'],1);
 });
 test('tank count accounts for unusable volume and reserve',(){
  final r=DesignSelections.tank(5,150,2,10,80,1000);
  expect(r['litres'],closeTo(1650,0.001));
  expect(r['gross'],closeTo(2062.5,0.001));
  expect(r['tankCount'],3);
 });
 test('transformer and UPS respect actual load and derating',(){
  expect(DesignSelections.transformer(80,0.8,80,0,100)['trial'],160);
  expect(DesignSelections.ups(4,1,48,90,80,0,1,0.8,80)['trialKva'],8);
 });
 test('motor is selected from shaft power not electrical input',(){
  final r=DesignSelections.pump(10,20,70,90,10);
  expect(r['motorKw'],4);
  expect(r['input'],greaterThan(r['shaft']!));
 });
 test('duct checks actual internal size against velocity target',(){
  final r=DesignSelections.duct(1000,4,200);
  expect(r['trialDiameter'],315);
  expect(r['velocityPass'],0);
 });
}
