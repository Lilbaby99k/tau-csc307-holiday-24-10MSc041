import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:app3_expense_tracker/screens/add_transaction_screen.dart';
import 'package:app3_expense_tracker/widgets/style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> openForm(
    WidgetTester tester,
    ValueChanged<Transaction?> result,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trackerTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result(
                  await Navigator.push<Transaction>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddTransactionScreen(),
                    ),
                  ),
                );
              },
              child: const Text('New'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
  }

  testWidgets('Save requires positive money, nonblank title and a category', (
    tester,
  ) async {
    await openForm(tester, (_) => fail('Invalid form was submitted'));
    await tester.enterText(find.byKey(const Key('title')), '   ');
    for (final value in [
      '',
      '-8',
      '0',
      '4.001',
      'NaN',
      'Infinity',
      '1,2,3',
      'no',
    ]) {
      await tester.enterText(find.byKey(const Key('amount')), value);
      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();
      expect(find.textContaining('above zero'), findsOneWidget);
    }
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Select a category.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('amount')), '12.30');
    await tester.enterText(find.byKey(const Key('title')), 'Lunch');
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Select a category.'), findsOneWidget);
  });

  testWidgets(
    'Pick a date, change type and return a fully populated transaction',
    (tester) async {
      Transaction? saved;
      await openForm(tester, (value) => saved = value);
      await tester.enterText(find.byKey(const Key('amount')), '20000.01');
      expect(find.text('20,000.01'), findsOneWidget);
      await tester.tap(find.text('Income'));
      await tester.enterText(find.byKey(const Key('title')), ' Allowance ');
      await tester.ensureVisible(find.text('Other'));
      await tester.tap(find.text('Other'));
      await tester.ensureVisible(find.byKey(const Key('date')));
      await tester.tap(find.byKey(const Key('date')));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      final day = DateTime.now().day == 12 ? 13 : 12;
      await tester.tap(find.text('$day'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();
      expect(saved!.date.day, day);
      expect(saved!.type, TransactionType.income);
      expect(saved!.category, Category.other);
      expect(saved!.title, 'Allowance');
      expect(saved!.kobo, BigInt.from(2000001));
    },
  );

  testWidgets('Keep kobo when typing and never reinterpret an invalid comma', (
    tester,
  ) async {
    await openForm(tester, (_) {});
    final amount = find.byKey(const Key('amount'));
    final field = tester.widget<TextField>(
      find.descendant(of: amount, matching: find.byType(TextField)),
    );
    expect(
      field.keyboardType,
      const TextInputType.numberWithOptions(decimal: true),
    );
    for (final text in [
      '1',
      '12',
      '123',
      '1234',
      '1,2345',
      '12,345.',
      '12,345.6',
      '12,345.67',
    ]) {
      await tester.enterText(amount, text);
      await tester.pump();
    }
    expect(find.text('12,345.67'), findsOneWidget);
    await tester.enterText(amount, '12');
    await tester.enterText(amount, '1,2');
    await tester.pumpAndSettle();
    expect(find.text('1,2'), findsOneWidget);
    expect(find.textContaining('above zero'), findsOneWidget);
    await tester.enterText(amount, '.50');
    await tester.pumpAndSettle();
    expect(find.textContaining('above zero'), findsNothing);
  });

  testWidgets('Cancel a tentative date without changing the transaction', (
    tester,
  ) async {
    Transaction? saved;
    await openForm(tester, (value) => saved = value);
    final today = DateTime.now();
    await tester.enterText(find.byKey(const Key('amount')), '.50');
    await tester.enterText(find.byKey(const Key('title')), 'Copy');
    await tester.tap(find.text('Other'));
    await tester.ensureVisible(find.byKey(const Key('date')));
    await tester.tap(find.byKey(const Key('date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(today.day == 7 ? '8' : '7'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save transaction'));
    await tester.pumpAndSettle();
    expect(saved!.date, DateTime(today.year, today.month, today.day));
    expect(saved!.kobo, BigInt.from(50));
  });
}
