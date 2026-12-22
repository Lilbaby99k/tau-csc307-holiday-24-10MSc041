import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app2_unit_converter/main.dart';

Future<void> choose(WidgetTester tester, String field, String option) async {
  final dropdown = find.byKey(ValueKey(field));
  await tester.ensureVisible(dropdown);
  await tester.tap(dropdown);
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

Future<void> openGpa(WidgetTester tester) async {
  await tester.tap(find.text('Quick GPA / CGPA'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Value and unit changes update or clear the result', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    final field = find.byType(TextFormField);
    await tester.enterText(field, '25');
    await tester.pump();
    expect(find.text('77 °F'), findsOneWidget);
    await tester.enterText(field, '-40');
    await tester.pump();
    expect(find.text('-40 °F'), findsOneWidget);
    await choose(tester, 'Category', 'Length');
    expect(find.text('Use zero or a positive value.'), findsOneWidget);
    expect(find.text('-40 °F'), findsNothing);
    await tester.enterText(field, '2');
    await tester.pump();
    await choose(tester, 'From', 'ft');
    expect(find.text('60.96 cm'), findsOneWidget);
    await tester.enterText(field, '');
    await tester.pump();
    expect(find.text('Enter a value.'), findsOneWidget);
    expect(find.text('60.96 cm'), findsNothing);
  });

  testWidgets('Invalid credits cannot be added, removal restores empty state',
      (tester) async {
    tester.view.physicalSize = const Size(410, 1050);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CalculatorApp());
    await openGpa(tester);
    final add = find.text('Add course');
    final field = find.byType(TextFormField);
    for (final input in ['', '0', '-2', '2.5', 'bad']) {
      await tester.enterText(field, input);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text('Add a course to calculate.'), findsOneWidget);
    }
    await tester.enterText(field, '3');
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('5.00'), findsOneWidget);
    expect(find.text('Enter credit units.'), findsNothing);
    await choose(tester, 'Grade', 'F');
    await tester.enterText(field, '1');
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('3.75'), findsOneWidget);
    for (final i in [2, 1]) {
      final remove = find.byTooltip('Remove course $i');
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
    }
    expect(find.text('Add a course to calculate.'), findsOneWidget);
  });

  testWidgets('Both tabs fit a narrow portrait view and retain the value',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CalculatorApp());
    await tester.enterText(find.byType(TextFormField), '25');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await openGpa(tester);
    await tester.ensureVisible(find.text('Add course'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Unit Converter'));
    await tester.pumpAndSettle();
    expect(find.text('77 °F'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Changing semesters keeps earlier courses and filters later ones',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CalculatorApp());
    await openGpa(tester);
    await tester.enterText(find.byType(TextFormField), '3');
    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();
    await choose(tester, 'Level and semester', '200 Level · 1st semester');
    expect(find.text('No courses in this semester.'), findsOneWidget);
    await choose(tester, 'Grade', 'F');
    await tester.enterText(find.byType(TextFormField), '1');
    await tester.tap(find.text('Add course'));
    await tester.pumpAndSettle();
    expect(find.text('3.75'), findsOneWidget);
    expect(find.text('Semester GPA   0.00'), findsOneWidget);
    await choose(tester, 'Level and semester', '100 Level · 1st semester');
    expect(find.text('5.00'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove course 1'));
    await tester.pumpAndSettle();
    await choose(tester, 'Level and semester', '200 Level · 1st semester');
    expect(find.text('0.00'), findsOneWidget);
  });
}
