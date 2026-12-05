import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/pump_curves.dart';
void main(){
 const pump=PumpCandidate('Synthetic test curve','Test only',2,5,20,[PumpPoint(5,35,65,1),PumpPoint(10,30,75,2),PumpPoint(20,20,70,3)]);
 test('calculates an intersection at the known duty',(){
  final r=evaluatePump(pump,designFlow:10,staticHead:20,designLoss:10,maxFlow:15,npsha:4,npshMargin:1);
  expect(r['pass'],true);
  expect(r['flowM3h'],closeTo(10,0.0001));
  expect(r['headM'],closeTo(30,0.0001));
 });
 test('rejects inadequate NPSH and no intersection',(){
  expect(evaluatePump(pump,designFlow:10,staticHead:20,designLoss:10,maxFlow:15,npsha:2,npshMargin:1)['pass'],false);
  expect(evaluatePump(pump,designFlow:10,staticHead:40,designLoss:10,maxFlow:15,npsha:4,npshMargin:1)['pass'],false);
 });
}
