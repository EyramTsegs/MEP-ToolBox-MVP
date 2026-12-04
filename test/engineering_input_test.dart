import 'package:flutter_test/flutter_test.dart';
import '../lib/widgets/engineering_input.dart';
void main(){
 test('engineering unit factors preserve canonical quantities',(){
  expect(engineeringUnits('m')['ft']!*10,closeTo(3.048,1e-9));
  expect(engineeringUnits('BTU/h')['TR']!*2,24000);
  expect(engineeringUnits('L/s')['L/min']!*60,1);
 });
 test('presets do not invent fire design criteria',(){
  expect(engineeringPresets('Verified design density','L/min/m²'),isEmpty);
  expect(engineeringPresets('Demand per person','L/day'),contains(150));
 });
}
