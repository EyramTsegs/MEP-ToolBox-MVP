import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/fire_pump_selection.dart';
void main(){
 const p=FirePumpModel('Synthetic curve','Test fixture','Test only',100,50,30,25,[FirePumpPoint(0,65),FirePumpPoint(100,50),FirePumpPoint(150,35)]);
 Map<String,dynamic> run(double head,double maxPressure)=>checkFirePump(p,designFlow:110,requiredHead:head,overloadPercent:150,overloadHeadPercent:65,maxChurnPercent:140,maxSuctionHead:5,maxDischargeHead:maxPressure);
 test('checks duty interpolation, overload, churn and driver',(){final r=run(45,80);expect(r['pass'],true);expect(r['dutyHeadM'],closeTo(47,1e-9));expect(r['maxDischargeHeadM'],70);});
 test('rejects insufficient head and excessive shutoff pressure',(){expect(run(48,80)['pass'],false);expect(run(45,69)['pass'],false);});
}
