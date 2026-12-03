import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/utils/calculators.dart';
void main() {
  test('single phase current uses power factor', () {
    final r = Calculators.electricalLoad(lightingW: 2300, socketCount: 0, acLoadKw: 0, waterHeaterKw: 0, otherLoadKw: 0, voltage: 230, powerFactor: 1);
    expect(r.currentAmps, closeTo(10, 0.001));
  });
  test('negative loads rejected', () {
    expect(() => Calculators.electricalLoad(lightingW: -1, socketCount: 0, acLoadKw: 0, waterHeaterKw: 0, otherLoadKw: 0, voltage: 230), throwsArgumentError);
  });
  test('resistive copper drop', () {
    final r = Calculators.cableSizing(amps: 10, distanceMeters: 20, installationType: 'conduit', material: 'copper');
    expect(r['voltageDrop'], '2.76 V');
  });
  test('lighting uses utilisation and maintenance', () {
    final r = Calculators.lightingDesign(roomType: 'office', areaSqm: 20, luxLevel: 500, lumensPerFitting: 2500, utilisationFactor: 0.8, maintenanceFactor: 0.8);
    expect(r['fittingsRequired'], 7);
  });
  test('fixture type affects flow', () {
    expect(Calculators.plumbingSizing(fixtureType: 'sink', quantity: 4)['pipeDiameter'], isNot(Calculators.plumbingSizing(fixtureType: 'basin', quantity: 4)['pipeDiameter']));
  });
  test('large AC load gets multiple units', () {
    final r = Calculators.acLoad(roomType: 'office', areaSqm: 100, ceilingHeight: 2.7, occupants: 5, sunExposure: true, equipmentLoad: 'high');
    expect(r['unitCount'], greaterThan(1));
    expect(r['totalCapacityBtu'], greaterThanOrEqualTo(r['coolingLoadBtu']));
  });
}
