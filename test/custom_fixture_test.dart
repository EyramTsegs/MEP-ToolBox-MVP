import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/calculators.dart';
void main(){
 test('custom fixture uses explicit project flow',(){
  expect(Calculators.plumbingSizing(fixtureType:'custom',quantity:2,flowPerFixture:0.25)['flowEstimate'],contains('0.50 L/s'));
  expect(()=>Calculators.plumbingSizing(fixtureType:'custom',quantity:2),throwsArgumentError);
  expect(()=>Calculators.plumbingSizing(fixtureType:'custom',quantity:2,flowPerFixture:0),throwsArgumentError);
 });
}
