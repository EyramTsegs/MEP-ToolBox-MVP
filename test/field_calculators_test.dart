import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/field_calculators.dart';
void main(){
 test('ohms law',(){expect(FieldCalculators.ohmsLaw(12,6)['current'],2);});
 test('energy cost',(){expect(FieldCalculators.energy(2,5,30,1.5)['cost'],450);});
 test('daily hours limit',(){expect(()=>FieldCalculators.energy(1,25,1,1),throwsArgumentError);});
 test('ventilation',(){expect(FieldCalculators.ventilation(20,3,6)['flow'],360);});
 test('duct area',(){expect(FieldCalculators.duct(720,2)['area'],closeTo(.1,1e-10));});
 test('storage reserve',(){expect(FieldCalculators.storage(5,100,2,10)['litres'],closeTo(1100,1e-9));});
 test('pump power',(){expect(FieldCalculators.pump(10,20,80)['input'],closeTo(2.4516625,1e-8));});
 test('pipe velocity',(){expect(FieldCalculators.pipe(1,25)['velocity'],closeTo(2.03718,1e-5));});
 test('cooling capacity',(){expect(FieldCalculators.cooling(12000)['tons'],1);});
 test('zero divisor rejected',(){expect(()=>FieldCalculators.ohmsLaw(12,0),throwsArgumentError);});
}
