
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/pipe_design.dart';
void main(){
 test('selects actual bore and meets both constraints',(){
 final r=selectWaterPipe(sizes:pprSizes,flowLs:0.5,lengthM:25,roughnessMm:0.007,fittingsK:5,maxVelocity:1.5,availableLossKpa:30);
 expect(r['velocityMps'],lessThanOrEqualTo(1.5));expect(r['lossKpa'],lessThanOrEqualTo(30));expect(r['boreMm'],lessThan(r['outsideDiameterMm'] as num));
 });
 test('rejects insufficient pressure budget',(){expect(()=>selectWaterPipe(sizes:pprSizes,flowLs:0.5,lengthM:25,roughnessMm:0.007,fittingsK:5,maxVelocity:1.5,availableLossKpa:0),throwsArgumentError);});
}
