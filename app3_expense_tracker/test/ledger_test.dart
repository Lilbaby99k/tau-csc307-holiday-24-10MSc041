import 'package:app3_expense_tracker/models/ledger.dart';
import 'package:app3_expense_tracker/models/money.dart';
import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction entry(
  String name,
  int naira,
  Category category,
  int day, {
  TransactionType type = TransactionType.expense,
}) => Transaction(
  title: name,
  kobo: BigInt.from(naira * 100),
  type: type,
  category: category,
  date: DateTime(2026, 12, day),
);

void main() {
  test('No sample data or starting allowance', () {
    final ledger = Ledger();
    expect(ledger.visible(), isEmpty);
    expect([
      ledger.income,
      ledger.expenses,
      ledger.balance,
    ], everyElement(BigInt.zero));
    expect(naira(ledger.balance), '₦0.00');
  });

  test(
    'Naira text converts directly to kobo with no floating point rounding',
    () {
      expect(parseKobo(' 0.01 '), BigInt.one);
      expect(parseKobo('1.2'), BigInt.from(120));
      expect(parseKobo('2,000.05'), BigInt.from(200005));
      expect(parseKobo('0.10')! + parseKobo('0.20')!, parseKobo('0.30'));
      expect(
        naira(-parseKobo('123456789012345678.99')!),
        '−₦123,456,789,012,345,678.99',
      );
    },
  );

  test(
    'Reject blank, malformed, zero, negative, non-finite and fractional kobo',
    () {
      for (final input in [
        '',
        ' ',
        '0',
        '00.00',
        '-1',
        'one',
        'NaN',
        'Infinity',
        '1e3',
        '1,0',
        '2,,000',
        '2.123',
        '2..0',
        '0.009',
        '4.',
      ]) {
        expect(parseKobo(input), isNull, reason: input);
      }
      expect(() => entry('  ', 4, Category.other, 3), throwsArgumentError);
      expect(() => entry('test', 0, Category.food, 3), throwsArgumentError);
    },
  );

  test('Reject mismatched categories and allow Other for either type', () {
    for (final type in TransactionType.values) {
      expect(entry('Misc', 50, Category.other, 2, type: type).type, type);
    }
    expect(
      () =>
          entry('Bus', 50, Category.transport, 2, type: TransactionType.income),
      throwsArgumentError,
    );
    expect(() => entry('Pay', 50, Category.salary, 2), throwsArgumentError);
  });

  test('All four examples, filters, deletion and idempotent undo', () {
    final mtn = entry('MTN bundle', 1000, Category.data, 21);
    final ledger = Ledger()
      ..add(
        entry(
          'Allowance',
          20000,
          Category.allowance,
          19,
          type: TransactionType.income,
        ),
      )
      ..add(entry('Jollof rice', 2000, Category.food, 22))
      ..add(mtn)
      ..add(entry('Bus to Ilorin', 3000, Category.transport, 20));
    final original = ledger.visible();
    expect(original.map((t) => t.date.day), [22, 21, 20, 19]);
    expect(ledger.visible(type: TransactionType.expense), hasLength(3));
    expect(ledger.visible(category: Category.data), [mtn]);
    expect(
      ledger.visible(category: Category.data, type: TransactionType.income),
      isEmpty,
    );
    expect(naira(ledger.income), '₦20,000.00');
    expect(naira(ledger.expenses), '₦6,000.00');
    expect(naira(ledger.balance), '₦14,000.00');
    ledger.remove(mtn);
    expect(naira(ledger.expenses), '₦5,000.00');
    expect(naira(ledger.balance), '₦15,000.00');
    ledger
      ..add(mtn)
      ..add(mtn);
    expect(ledger.visible(), original);
    expect(naira(ledger.expenses), '₦6,000.00');
    expect(naira(ledger.balance), '₦14,000.00');
  });

  test(
    'Identical entries have different IDs and a negative balance is valid',
    () {
      final a = entry('Bus', 100, Category.transport, 20);
      final b = entry('Bus', 100, Category.transport, 20);
      final ledger = Ledger()
        ..add(a)
        ..add(b);
      expect(a.id, isNot(b.id));
      expect(naira(ledger.balance), '−₦200.00');
      ledger.remove(a);
      expect(ledger.visible(), [b]);
      ledger.add(a);
      expect(ledger.visible(), [b, a]);
    },
  );
}
