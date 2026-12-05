
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/service_design.dart';
void main(){
 test('occupancy and area flow with distribution effectiveness',(){
  final r=ventilationDemand(10,100,5,0.5,0.8);
  expect(r['litres'],125);
  expect(r['flow'],450);
 });
 test('drainage trial meets design flow and minimum bore',(){
  final r=drainageCapacity(2,1,0.011,50,100,10);
  expect(r['bore'],greaterThanOrEqualTo(100));expect(r['capacity'],greaterThanOrEqualTo(2));expect(r['fall'],100);
 });
}
