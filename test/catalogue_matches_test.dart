import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/data/manufacturer_catalogue.dart';
import 'package:mep_toolbox/utils/catalogue_matches.dart';
void main(){
 test('generator filters both kW and kVA and distinguishes prime/standby',(){
  expect(generatorMatches(manufacturerCatalogue.where((r)=>r.manufacturer=='Cummins'),minimumKva:21,minimumKw:17,duty:'standby').first.model,'C22D5');
  expect(generatorMatches(manufacturerCatalogue.where((r)=>r.manufacturer=='Cummins'),minimumKva:21,minimumKw:17,duty:'prime').first.model,'C33D5');
  expect(generatorMatches(manufacturerCatalogue.where((r)=>r.manufacturer=='Cummins'),minimumKva:20,minimumKw:17,duty:'prime').first.model,'C33D5');
 });
 test('UPS filters real and apparent power independently',(){
  expect(upsMatches(manufacturerCatalogue,minimumKva:2,minimumKw:2).first.model,'SRT3000XLI');
  expect(upsMatches(manufacturerCatalogue,minimumKva:6,minimumKw:2),isEmpty);
 });
 test('breaker does not assume fault capacity, phase, or change selected current',(){
  expect(breakerMatches(manufacturerCatalogue,nominalA:32,voltage:230,prospectiveKa:5).single.model,'A9F74232');
  expect(breakerMatches(manufacturerCatalogue,nominalA:32,voltage:230,prospectiveKa:7),isEmpty);
  expect(breakerMatches(manufacturerCatalogue,nominalA:32,voltage:400,prospectiveKa:5),isEmpty);
  expect(breakerMatches(manufacturerCatalogue,nominalA:32,voltage:230,prospectiveKa:null),isEmpty);
 });
}
