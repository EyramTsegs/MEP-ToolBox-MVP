import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/load_schedule.dart';
void main(){
 test('schedule totals equipment quantities and simultaneous demand, and excludes non-backup appliances',(){
  const rooms=[
   LoadRoom(1,name:'Living room',items:[LoadItem(id:2,kind:'LED lamp',quantity:'8',watts:'15'),LoadItem(id:3,kind:'Television',watts:'200')]),
   LoadRoom(4,name:'Kitchen',items:[LoadItem(id:5,kind:'Refrigerator',watts:'400',simultaneous:'100'),LoadItem(id:6,kind:'Electric range (one burner)',watts:'2400',backup:false)]),
  ];
  expect(scheduleTotals(rooms)['totalKw'],closeTo(3.12,0.00001));
  expect(scheduleTotals(rooms,backupOnly:true)['totalKw'],closeTo(0.72,0.00001));
 });
 test('incomplete appliance row is rejected',(){
  expect(()=>scheduleTotals(const [LoadRoom(1,name:'Kitchen',items:[LoadItem(id:2)])]),throwsArgumentError);
 });
}
