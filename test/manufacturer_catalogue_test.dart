import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/data/manufacturer_catalogue.dart';
void main(){
 test('bundled product records have stable unique IDs and sources',(){
  expect(manufacturerCatalogue.length,59);
  expect(manufacturerCatalogue.map((r)=>r.id).toSet().length,manufacturerCatalogue.length);
  expect(manufacturerCatalogue.every((r)=>r.source.startsWith('https://')&&r.id.startsWith('builtin:')),true);
 });
 test('nominal data do not fabricate complete pump curves',(){
  expect(manufacturerCatalogue.where((r)=>r.kind=='Water pump'||r.kind=='Fire pump').every((r)=>!r.data.containsKey('curve')),true);
 });
}
