import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app2_unit_converter/main.dart';

void screen(WidgetTester tester, double width, double height) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> press(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String field, String option) async {
  await press(tester, find.byKey(ValueKey(field)));
  await press(tester, find.text(option).last);
}

Future<void> openGpa(WidgetTester tester) async {
  await tester.pumpWidget(const CalculatorApp());
  await press(tester, find.textContaining('GPA / CGPA'));
}

Future<void> addCourse(WidgetTester tester, String units, String grade) async {
  final field = find.byType(TextFormField);
  await tester.ensureVisible(field);
  await tester.enterText(field, units);
  await tester.pumpAndSettle();
  await choose(tester, 'Grade', grade);
  await press(tester, find.text('Add course'));
}

String? score(WidgetTester tester, String name) =>
    tester.widget<Text>(find.byKey(ValueKey('score-$name'))).data;

void main() {
  testWidgets('Value and unit changes update or clear the result', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    final field = find.byType(TextFormField);
    await tester.enterText(field, '25');
    await tester.pumpAndSettle();
    expect(find.text('77 °F'), findsOneWidget);
    await tester.enterText(field, '-40');
    await tester.pumpAndSettle();
    expect(find.text('-40 °F'), findsOneWidget);
    await choose(tester, 'Category', 'Length');
    expect(find.text('Use zero or a positive value.'), findsOneWidget);
    expect(find.text('-40 °F'), findsNothing);
    await tester.enterText(field, '2');
    await tester.pumpAndSettle();
    await choose(tester, 'From', 'ft');
    expect(find.text('60.96 cm'), findsOneWidget);
    await tester.enterText(field, '');
    await tester.pumpAndSettle();
    expect(find.text('Enter a value.'), findsOneWidget);
    expect(find.text('60.96 cm'), findsNothing);
  });

  testWidgets('Swapping units keeps the typed value and reverses direction', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.enterText(find.byType(TextFormField), '77');
    await tester.pumpAndSettle();
    await press(tester, find.byTooltip('Swap units'));
    expect(find.text('25 °C'), findsOneWidget);
    expect(find.text('From 77 °F'), findsOneWidget);
  });

  testWidgets('Invalid credits cannot enter the list, removal clears results', (
    tester,
  ) async {
    screen(tester, 410, 1050);
    await openGpa(tester);
    await choose(tester, 'Grade', 'A');
    final add = find.text('Add course');
    final field = find.byType(TextFormField);
    for (final input in ['', '0', '-2', '2.5', 'bad']) {
      await tester.enterText(field, input);
      await tester.pumpAndSettle();
      await press(tester, add);
      expect(find.text('Add a course to calculate.'), findsOneWidget);
    }
    await tester.enterText(field, '3');
    await tester.pumpAndSettle();
    await press(tester, add);
    expect(score(tester, 'CGPA'), '5.00');
    expect(find.text('Enter credit units.'), findsNothing);
    await addCourse(tester, '1', 'F');
    expect(score(tester, 'CGPA'), '3.75');
    for (final i in [2, 1]) {
      await press(tester, find.byTooltip('Remove course $i'));
    }
    expect(find.text('Add a course to calculate.'), findsOneWidget);
  });

  testWidgets('Each course requires an explicit grade', (tester) async {
    await openGpa(tester);
    await addCourse(tester, '3', 'A');
    await tester.enterText(find.byType(TextFormField), '2');
    await tester.pumpAndSettle();
    await press(tester, find.text('Add course'));
    expect(find.text('Select a grade.'), findsOneWidget);
    expect(find.text('Courses (1)'), findsOneWidget);
    await choose(tester, 'Grade', 'C');
    await press(tester, find.text('Add course'));
    expect(score(tester, 'Semester GPA'), '4.20');
    expect(find.text('Select a grade.'), findsNothing);
  });

  testWidgets('Both tabs fit at 320 pixels and keep their data', (
    tester,
  ) async {
    screen(tester, 320, 640);
    await tester.pumpWidget(const CalculatorApp());
    await tester.enterText(find.byType(TextFormField), '25');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await press(tester, find.text('GPA / CGPA'));
    await addCourse(tester, '4', 'B');
    await press(tester, find.text('Show semester totals'));
    expect(find.text('16 points ÷ 4 units = 4.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await press(tester, find.text('Converter'));
    expect(find.text('77 °F'), findsOneWidget);
    await press(tester, find.text('GPA / CGPA'));
    expect(score(tester, 'CGPA'), '4.00');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Large text and short screens allow scrolling to course removal',
    (tester) async {
      screen(tester, 320, 460);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openGpa(tester);
      await addCourse(tester, '3', 'C');
      expect(score(tester, 'CGPA'), '3.00');
      await press(tester, find.byTooltip('Remove course 1'));
      expect(find.text('No courses in this semester.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Changing semesters keeps earlier courses and filters later ones',
    (tester) async {
      screen(tester, 390, 1000);
      await openGpa(tester);
      await addCourse(tester, '3', 'A');
      await choose(tester, 'Level and semester', '200 Level · 1st semester');
      expect(find.text('No courses in this semester.'), findsOneWidget);
      await addCourse(tester, '1', 'F');
      expect(score(tester, 'CGPA'), '3.75');
      expect(score(tester, 'Semester GPA'), '0.00');
      await choose(tester, 'Level and semester', '100 Level · 1st semester');
      expect(score(tester, 'CGPA'), '5.00');
      await press(tester, find.byTooltip('Remove course 1'));
      await choose(tester, 'Level and semester', '200 Level · 1st semester');
      expect(score(tester, 'CGPA'), '0.00');
    },
  );
}
