import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/models/estimate.dart';
void main(){
 test('cost layers use documented bases',(){
  final e=Estimate(lines:[EstimateLine('Cable','m',10,20,5)],wastePercent:10,transport:30,overheadPercent:10,profitPercent:10,taxPercent:10);
  expect(e.materials,200);expect(e.labour,50);expect(e.waste,20);expect(e.direct,300);
  expect(e.overhead,30);expect(e.profit,33);expect(e.beforeTax,363);expect(e.tax,36.3);expect(e.grandTotal,399.3);
 });
 test('zero default tax and rates',(){expect(Estimate().grandTotal,0);});
 test('round line amounts to pesewas',(){expect(EstimateLine('Item','m',3,0.333,0).material,1);});
 test('invalid rates and quantities rejected',(){expect(()=>EstimateLine('Cable','m',-1,20,5),throwsArgumentError);expect(()=>EstimateLine('Cable','m',1,double.nan,5),throwsArgumentError);});
 test('stored estimate round trip',(){final e=Estimate(lines:[EstimateLine('Cable','m',2,10,3)],company:'Test',taxPercent:5);final restored=Estimate.fromJson(e.toJson());expect(restored.company,'Test');expect(restored.grandTotal,e.grandTotal);});
}
