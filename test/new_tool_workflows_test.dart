import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/screens/network_services_screen.dart';
import 'package:mep_toolbox/screens/shared_ahu_screen.dart';
import 'package:mep_toolbox/screens/fire_network_screen.dart';
import 'package:mep_toolbox/screens/fire_pump_screen.dart';
import 'package:mep_toolbox/screens/tool_catalog.dart';
import 'package:mep_toolbox/widgets/result_card.dart';

void main(){
 testWidgets('multi-zone ventilation requests only fields for the selected method',(tester)async{
  await tester.pumpWidget(const MaterialApp(home:NetworkServicesScreen(drainage:false)));
  await tester.ensureVisible(find.text('Add zone'));await tester.tap(find.text('Add zone'));await tester.pumpAndSettle();
  expect(find.text('Design flow (L/s)'),findsOneWidget);
  expect(find.text('Design occupants'),findsNothing);
  final field=find.widgetWithText(TextFormField,'Design flow (L/s)');
  await tester.ensureVisible(field);await tester.enterText(field,'100');
  await tester.ensureVisible(find.text('Calculate'));await tester.tap(find.text('Calculate'));await tester.pumpAndSettle();
  expect(find.byType(ResultCard),findsWidgets);
  await tester.ensureVisible(field);await tester.enterText(field,'120');await tester.pumpAndSettle();
  expect(find.byType(ResultCard),findsNothing);
  expect(tester.takeException(),isNull);
 });
 for(final item in <String,Widget>{'drainage':const NetworkServicesScreen(drainage:true),'shared air handler':const SharedAhuScreen(),'fire network':const FireNetworkScreen(),'fire pump':const FirePumpScreen()}.entries){
  testWidgets('${item.key} form opens on a narrow phone',(tester)async{
   tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(360,720);
   addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
   await tester.pumpWidget(MaterialApp(home:item.value));
   expect(find.byType(Scaffold),findsOneWidget);
   expect(tester.takeException(),isNull);
  });
 }
 for(final tool in toolCatalog.where((t)=>t.category!='BOQ'&&t.title!='Building MEP summary')){
  testWidgets('${tool.title} opens with no layout exception',(tester)async{
   tester.view.devicePixelRatio=1;tester.view.physicalSize=const Size(390,844);
   addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
   await tester.pumpWidget(MaterialApp(home:Builder(builder:tool.builder)));
   expect(find.byType(Scaffold),findsOneWidget);
   expect(tester.takeException(),isNull);
  });
 }
}
