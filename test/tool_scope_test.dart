import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/screens/tool_catalog.dart';
import 'package:mep_toolbox/screens/lighting_design_screen.dart';
import 'package:mep_toolbox/widgets/space_picker.dart';
import 'package:mep_toolbox/widgets/engineering_input.dart';

void main(){
 test('reference presets are specific to the input rather than its units',(){
  expect(engineeringPresets('Power factor','0–1'),contains(0.9));
  expect(engineeringPresets('Utilisation factor','0–1'),isEmpty);
  expect(engineeringPresets('Maintenance factor','0–1'),isEmpty);
  expect(engineeringPresets('Verified design density','L/min/m²'),isEmpty);
 });
 for(final title in ['Generator capacity','Transformer capacity','UPS battery energy','Water storage','Pressure converter','Ohm’s law']){
  testWidgets('$title does not request an unrelated room',(tester) async {
   final tool=toolCatalog.singleWhere((t)=>t.title==title);
   await tester.pumpWidget(MaterialApp(home:Builder(builder:tool.builder)));
   expect(find.byType(SpacePicker),findsNothing);
   expect(tester.takeException(),isNull);
  });
 }
 testWidgets('lighting keeps space selection for illuminance targets',(tester) async {
  await tester.pumpWidget(const MaterialApp(home:LightingDesignScreen()));
  expect(find.byType(SpacePicker),findsOneWidget);
  expect(tester.takeException(),isNull);
 });
}
