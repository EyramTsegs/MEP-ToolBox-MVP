import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/space_catalog.dart';
void main(){
 test('residential spaces include service and circulation rooms',(){
  expect(spaceCatalog['Residential'],containsAll(['Kitchen','Bathroom','Laundry','Garage','Staircase','Pantry']));
  expect(spaceCatalog.keys,containsAll(['Healthcare','Industrial','Educational','Custom']));
 });
 test('critical spaces require independently verified lighting design',(){
  expect(illustrativeLux['Operating theatre'],isNull);
  expect(illustrativeLux['Kitchen worktop'],500);
  expect(nominalCoolingHp(12000),'1.5');
  expect(nominalCoolingHp(12345),isNull);
 });
}
