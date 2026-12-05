import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/zone_design.dart';
void main(){
 test('lighting grid never reduces required fitting count',(){
  final r=lightingZone(area:20,lux:500,lumens:2500,watts:18,uf:0.8,mf:0.8,length:5,width:4);
  expect(r['fittingsRequired'],greaterThanOrEqualTo(7));
  expect(r['achievedLux'],greaterThanOrEqualTo(500));
 });
 test('heat balance separates ventilation sensible and latent contributions',(){
  final r=coolingHeatBalance(opaqueArea:20,opaqueU:1,roofArea:0,roofU:0,glassArea:5,glassU:2,deltaT:10,solarIrradiance:200,shgc:0.5,occupants:2,sensiblePersonW:75,latentPersonW:55,lightingW:100,equipmentW:200,freshAirLs:20,humidityDifferenceGkg:5);
  expect(r['conductionW'],300);
  expect(r['solarW'],500);
  expect(r['outdoorSensibleW'],closeTo(241.44,0.01));
  expect(r['outdoorLatentW'],closeTo(300.12,0.01));
 });
 test('cooling selection applies site correction and does not confuse cooling and input power',(){
  final r=coolingSelection(loadKw:5,reservePercent:10,siteFactor:0.9,cop:3);
  expect(r['recommendedSizeBtu'],24000);
  expect(r['electricalInputKw'],closeTo(2.345,0.01));
 });
}
