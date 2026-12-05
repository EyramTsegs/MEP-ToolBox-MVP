import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/detailed_generator.dart';
void main(){
 test('generator uses backed up appliances and worst phase rather than balanced whole building total',(){
  final d={'designVersion':1,'voltage':400,'backupKw':8.05,'backupKva':9.2,'backupPhaseEquivalentKva':13.8,'backupStartingPhaseEquivalentKva':19.8,'totalLoadKw':50};
  final r=sizeGeneratorFromDetailedDesign(d,ratedPf:0.8,loadingPercent:80,reservePercent:0,siteFactor:1,extraStartingEquivalentKva:0);
  expect(r['runningKw'],8.05);
  expect(r['minimumContinuousKva'],closeTo(17.25,1e-8));
  expect(r['startingScreenKva'],19.8);
  expect(r['trialKva'],20);
 });
 test('reject missing or invalid backup data',(){
  expect(()=>sizeGeneratorFromDetailedDesign({'designVersion':1,'voltage':230,'backupKw':0,'backupKva':0,'backupPhaseEquivalentKva':0,'backupStartingPhaseEquivalentKva':0},ratedPf:0.8,loadingPercent:80,reservePercent:0,siteFactor:1,extraStartingEquivalentKva:0),throwsArgumentError);
 });
}
