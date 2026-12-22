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
  await press(tester, find.text(category).last);
  await press(tester, find.text('Save transaction'));
  expect(find.text('Add transaction'), findsOneWidget);
}

Future<void> filter(WidgetTester tester, String key, String option) async {
  await press(tester, find.byKey(Key(key)));
  await press(tester, find.text(option).last);
}

Future<void> example(WidgetTester tester) async {
  await add(tester, 'Allowance', '20000', 'Allowance', income: true);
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
    expect(find.text('Allowance · Income'), findsOneWidget);
    await filter(tester, 'All types', 'Expense');
    expect(find.byType(TransactionRow), findsNWidgets(3));
    expect(find.text('Allowance'), findsNothing);
    await filter(tester, 'All categories', 'Data');
    expect(find.byType(TransactionRow), findsOneWidget);
    expect(find.text('MTN bundle'), findsOneWidget);
    expect(find.text('₦14,000.00'), findsOneWidget);
    await filter(tester, 'All types', 'Income');
    expect(find.text('Allowance'), findsOneWidget);
    expect(find.text('All categories'), findsOneWidget);
    await filter(tester, 'All categories', 'Gift');
    expect(find.textContaining('No transactions match'), findsOneWidget);
    expect(find.text('₦6,000.00'), findsOneWidget);
    await filter(tester, 'All categories', 'All categories');
    expect(find.text('Allowance'), findsOneWidget);
    await filter(tester, 'All types', 'All types');
    expect(find.byType(TransactionRow), findsNWidgets(4));
  });

  testWidgets(
    'Switching types changes the grid and clears only incompatible choices',
    (tester) async {
      await launch(tester);
      await press(tester, find.text('Add transaction'));
      expect(find.text('e.g. Jollof rice'), findsOneWidget);
      for (final name in ['Food', 'Transport', 'Data', 'Other']) {
        expect(find.text(name), findsOneWidget);
      }
      await press(tester, find.text('Food'));
      await press(tester, find.text('Income'));
      expect(find.text('e.g. Monthly allowance'), findsOneWidget);
      for (final name in ['Allowance', 'Salary', 'Gift', 'Other']) {
        expect(find.text(name), findsOneWidget);
      }
      for (final name in ['Food', 'Transport', 'Data']) {
        expect(find.text(name), findsNothing);
      }
      await tester.enterText(find.byKey(const Key('amount')), '450.07');
      await tester.enterText(find.byKey(const Key('title')), 'Weekend support');
      await press(tester, find.text('Save transaction'));
      expect(find.text('Select a category.'), findsOneWidget);
      await press(tester, find.text('Gift'));
      await press(tester, find.text('Expense'));
      expect(find.text('Gift'), findsNothing);
      expect(find.text('Weekend support'), findsOneWidget);
      expect(find.text('450.07'), findsOneWidget);
      await press(tester, find.text('Save transaction'));
      expect(find.text('Select a category.'), findsOneWidget);
      await press(tester, find.text('Other'));
      await press(tester, find.text('Income'));
      await press(tester, find.text('Save transaction'));
      expect(find.text('Other · Income'), findsOneWidget);
      expect(find.text('+₦450.07'), findsOneWidget);
    },
  );

  testWidgets(
    'Filter income by source, retain the totals and reset on Expense',
    (tester) async {
      await launch(tester);
      await add(tester, 'Tutoring', '1200', 'Salary', income: true);
      await add(tester, 'Birthday', '50', 'Gift', income: true);
      await add(tester, 'Lunch', '100', 'Food');
      await filter(tester, 'All types', 'Income');
      expect(find.byType(TransactionRow), findsNWidgets(2));
      await filter(tester, 'All categories', 'Salary');
      expect(find.text('Tutoring'), findsOneWidget);
      expect(find.text('Birthday'), findsNothing);
      expect(find.text('₦1,150.00'), findsOneWidget);
      await filter(tester, 'All types', 'All types');
      expect(find.text('Tutoring'), findsOneWidget);
      expect(find.byType(TransactionRow), findsOneWidget);
      await filter(tester, 'All types', 'Expense');
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Tutoring'), findsNothing);
      expect(find.text('₦1,150.00'), findsOneWidget);
    },
  );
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
  testWidgets(
    'Scroll to an older transaction and undo its removal without changing order',
    (tester) async {
      await launch(tester, size: const Size(320, 568));
      for (var i = 1; i <= 12; i++) {
        await add(tester, 'Journey $i', '1.05', 'Transport');
      }
      expect(find.text('−₦12.60'), findsOneWidget);
      final oldest = find.text('Journey 1');
      expect(oldest.hitTestable(), findsNothing);
      await tester.scrollUntilVisible(
        oldest,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.drag(oldest, const Offset(-280, 0));
      await tester.pumpAndSettle();
      expect(oldest, findsNothing);
      await press(tester, find.text('Undo'));
      await tester.scrollUntilVisible(
        oldest,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(oldest.hitTestable(), findsOneWidget);
      expect(
        tester.getTopLeft(oldest).dy,
        greaterThan(tester.getTopLeft(find.text('Journey 2')).dy),
      );
    },
  );

  testWidgets(
    'Open filters and pick a date on a compact phone with enlarged text and safe insets',
    (tester) async {
      await launch(tester, size: const Size(320, 568), scale: 2);
      tester.view.padding = const FakeViewPadding(top: 28, bottom: 22);
      addTearDown(tester.view.resetPadding);
      await tester.pumpAndSettle();
      await filter(tester, 'All categories', 'Transport');
      await filter(tester, 'All types', 'Expense');
      await press(tester, find.text('Add transaction'));
      await press(tester, find.byKey(const Key('date')));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await press(tester, find.text('Cancel'));
      await press(tester, find.text('Save transaction'));
      expect(find.text('Enter a title.'), findsOneWidget);
      expect(find.text('Select a category.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [const Size(320, 568), const Size(390, 844)]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'Scroll form, large values and delete with ${size.width}px and ${scale}x text',
        (tester) async {
          await launch(tester, size: size, scale: scale);
          await press(tester, find.text('Add transaction'));
          final amount = find.byKey(const Key('amount'));
          final title = find.byKey(const Key('title'));
          await tester.showKeyboard(amount);
          tester.view.viewInsets = const FakeViewPadding(bottom: 265);
          await tester.pumpAndSettle();
          await tester.enterText(amount, '9007199254740993.31');
          await tester.pumpAndSettle();
          await press(tester, find.text('Income'));
          await tester.ensureVisible(title);
          await tester.showKeyboard(title);
          final longName =
              'Campus holiday travel contribution across several destinations ' *
              2;
          await tester.enterText(title, longName);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.byKey(const Key('date')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('date')).hitTestable(), findsOneWidget);
          await press(tester, find.text('Salary'));
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();
          await press(tester, find.text('Save transaction'));
          expect(find.text('₦9,007,199,254,740,993.31'), findsNWidgets(2));
          await tester.scrollUntilVisible(
            find.byType(Dismissible),
            160,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(find.text(longName.trim()), findsOneWidget);
          final row = tester.getRect(find.byType(Dismissible));
          final y = (row.top + 30).clamp(20.0, size.height - 125);
          await tester.dragFrom(
            Offset(size.width - 26, y),
            Offset(-size.width * 0.8, 0),
          );
          await tester.pumpAndSettle();
          expect(find.text('Undo').hitTestable(), findsOneWidget);
          await press(tester, find.text('Undo'));
          await tester.scrollUntilVisible(
            find.byType(Dismissible),
            160,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(find.byType(Dismissible), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
