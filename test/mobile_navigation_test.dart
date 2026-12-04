import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mep_toolbox/screens/home_screen.dart';
import 'package:mep_toolbox/screens/tools_screen.dart';
import 'package:mep_toolbox/screens/tool_catalog.dart';
import 'package:mep_toolbox/widgets/result_card.dart';
import 'package:mep_toolbox/theme.dart';

void main() {
  test('catalogue has 36 calculators, building summary and one BOQ entry', () {
    expect(toolCatalog.length, 38);
    expect(toolCatalog.where((t) => t.category != 'BOQ').length, 37);
    expect(toolCatalog.map((t) => t.title).toSet().length, 38);
    expect(toolCatalog.every((t) => categories.containsKey(t.category)), isTrue);
  });

  void phone(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('home opens electrical catalogue on a phone-sized layout', (tester) async {
    phone(tester);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.theme, home: const HomeScreen()));
    await tester.tap(find.text('Electrical'));
    await tester.pumpAndSettle();
    expect(find.text('Engineering tools'), findsOneWidget);
    expect(find.text('Electrical load'), findsOneWidget);
    expect(find.text('Air conditioning'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tool search opens calculator and clears stale results', (tester) async {
    phone(tester);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.theme, home: const ToolsScreen()));
    await tester.enterText(find.byType(TextField), 'Ohm');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ohm’s law'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), '12');
    await tester.enterText(fields.at(1), '6');
    await tester.ensureVisible(find.text('Calculate'));
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();
    expect(find.byType(ResultCard), findsOneWidget);
    expect(find.text('2.000 A'), findsOneWidget);
    expect(find.text('24.000 W'), findsOneWidget);
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), '0');
    await tester.pumpAndSettle();
    expect(find.byType(ResultCard), findsNothing);
    await tester.ensureVisible(find.text('Calculate'));
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();
    expect(find.byType(ResultCard), findsNothing);
    expect(find.text('Enter valid non-negative inputs; divisors must be positive.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
