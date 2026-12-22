import 'package:app3_expense_tracker/main.dart';
import 'package:app3_expense_tracker/widgets/transaction_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> launch(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewInsets();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await tester.pumpWidget(const ExpenseTrackerApp());
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> add(
  WidgetTester tester,
  String title,
  String amount,
  String category, {
  bool income = false,
}) async {
  await press(tester, find.text('Add transaction'));
  await tester.enterText(find.byKey(const Key('amount')), amount);
  if (income) await press(tester, find.text('Income'));
  await tester.enterText(find.byKey(const Key('title')), title);
  await press(tester, find.text(category));
  await press(tester, find.text('Save transaction'));
  expect(find.text('Add transaction'), findsOneWidget);
}

Future<void> filter(WidgetTester tester, String key, String option) async {
  await press(tester, find.byKey(Key(key)));
  await press(tester, find.text(option).last);
}

Future<void> example(WidgetTester tester) async {
  await add(tester, 'Allowance', '20000', 'Other', income: true);
  await add(tester, 'Bus to Ilorin', '3000', 'Transport');
  await add(tester, 'MTN bundle', '1000', 'Data');
  await add(tester, 'Jollof rice', '2000', 'Food');
}

void main() {
  testWidgets(
    'Start empty and cancel via toolbar or Android back without saving',
    (tester) async {
      await launch(tester);
      expect(find.text('₦0.00'), findsNWidgets(3));
      expect(find.byType(TransactionRow), findsNothing);
      await press(tester, find.text('Add transaction'));
      await tester.enterText(find.byKey(const Key('amount')), '100');
      await press(tester, find.byTooltip('Back'));
      await press(tester, find.text('Add transaction'));
      expect(find.text('100'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('No transactions yet'), findsOneWidget);
      expect(find.text('₦0.00'), findsNWidgets(3));
    },
  );

  testWidgets('Combine filters, reset individually, and keep overall totals', (
    tester,
  ) async {
    await launch(tester);
    await example(tester);
    expect(find.text('₦20,000.00'), findsOneWidget);
    expect(find.text('₦6,000.00'), findsOneWidget);
    expect(find.text('₦14,000.00'), findsOneWidget);
    expect(find.text('Other · Income'), findsOneWidget);
    await filter(tester, 'All types', 'Expense');
    expect(find.byType(TransactionRow), findsNWidgets(3));
    expect(find.text('Allowance'), findsNothing);
    await filter(tester, 'All categories', 'Data');
    expect(find.byType(TransactionRow), findsOneWidget);
    expect(find.text('MTN bundle'), findsOneWidget);
    expect(find.text('₦14,000.00'), findsOneWidget);
    await filter(tester, 'All types', 'Income');
    expect(find.textContaining('No transactions match'), findsOneWidget);
    expect(find.text('₦6,000.00'), findsOneWidget);
    await filter(tester, 'All categories', 'All categories');
    expect(find.text('Allowance'), findsOneWidget);
    await filter(tester, 'All types', 'All types');
    expect(find.byType(TransactionRow), findsNWidgets(4));
  });
  testWidgets('Swipe a filtered row, then undo the exact item once', (
    tester,
  ) async {
    await launch(tester);
    await example(tester);
    final mtn = tester
        .widget<TransactionRow>(
          find.widgetWithText(TransactionRow, 'MTN bundle'),
        )
        .entry;
    await filter(tester, 'All categories', 'Data');
    await tester.drag(find.byType(Dismissible), const Offset(-340, 0));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionRow), findsNothing);
    expect(find.text('MTN bundle deleted'), findsOneWidget);
    expect(find.text('₦5,000.00'), findsOneWidget);
    expect(find.text('₦15,000.00'), findsOneWidget);
    await press(tester, find.text('Undo'));
    expect(
      tester.widget<TransactionRow>(find.byType(TransactionRow)).entry,
      same(mtn),
    );
    expect(find.text('₦6,000.00'), findsOneWidget);
    expect(find.text('₦14,000.00'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
    await filter(tester, 'All categories', 'All categories');
    expect(find.byType(TransactionRow), findsNWidgets(4));
    expect(find.text('MTN bundle'), findsOneWidget);
  });

  testWidgets(
    'Deleting the last item resets the totals; Undo restores a negative balance',
    (tester) async {
      await launch(tester);
      await add(tester, 'Bus', '0.50', 'Transport');
      expect(find.text('−₦0.50'), findsNWidgets(2));
      await tester.drag(find.byType(Dismissible), const Offset(-320, 0));
      await tester.pumpAndSettle();
      expect(find.text('₦0.00'), findsNWidgets(3));
      expect(find.text('No transactions yet'), findsOneWidget);
      await press(tester, find.text('Undo'));
      expect(find.text('−₦0.50'), findsNWidgets(2));
      expect(find.text('Bus'), findsOneWidget);
    },
  );
}
