import 'transaction.dart';

/// One source of truth. Filtering builds a view without touching the totals.
class Ledger {
  final List<Transaction> _entries = [];

  BigInt get income => _total(TransactionType.income);
  BigInt get expenses => _total(TransactionType.expense);
  BigInt get balance => income - expenses;
  bool get isEmpty => _entries.isEmpty;

  BigInt _total(TransactionType type) => _entries
      .where((entry) => entry.type == type)
      .fold(BigInt.zero, (total, entry) => total + entry.kobo);

  List<Transaction> visible({TransactionType? type, Category? category}) =>
      _entries
          .where(
            (entry) =>
                (type == null || entry.type == type) &&
                (category == null || entry.category == category),
          )
          .toList(growable: false);

  // Restoring the same object also restores its order among same-day entries.
  void add(Transaction entry) {
    if (_entries.any((other) => other.id == entry.id)) return;
    _entries.add(entry);
    _entries.sort((a, b) {
      final byDay = b.date.compareTo(a.date);
      return byDay != 0 ? byDay : b.id.compareTo(a.id);
    });
  }

  void remove(Transaction entry) => _entries.remove(entry);
}
