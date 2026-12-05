import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/models/estimate.dart';
void main(){
 test('import history persists and remaps when projects are copied',(){
  final original=Estimate(lines:[EstimateLine('Cable','m',10,5,2)],importedCalculationIds:['record-a']);
  final restored=Estimate.fromJson(original.toJson());
  expect(restored.importedCalculationIds,{'record-a'});
  final copy=restored.remapImportedCalculations({'record-a':'new-a'});
  expect(copy.importedCalculationIds,{'new-a'});
  expect(copy.grandTotal,70);
  expect(original.importedCalculationIds,{'record-a'});
 });
 test('legacy estimates remain readable',(){
  final json=Estimate().toJson()..remove('importedCalculationIds');
  expect(Estimate.fromJson(json).importedCalculationIds,isEmpty);
 });
}
