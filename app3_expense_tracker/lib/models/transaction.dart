enum TransactionType {
  expense('Expense'),
  income('Income');

  const TransactionType(this.label);
  final String label;

  List<Category> get categories => switch (this) {
    expense => const [
      Category.food,
      Category.transport,
      Category.data,
      Category.other,
    ],
    income => const [
      Category.allowance,
      Category.salary,
      Category.gift,
      Category.other,
    ],
  };
}

enum Category {
  food('Food'),
  transport('Transport'),
  data('Data'),
  allowance('Allowance'),
  salary('Salary'),
  gift('Gift'),
  other('Other');

  const Category(this.label);
  final String label;
}

/// IDs are assigned once on creation, never based on the filtered row index.
class Transaction {
  Transaction({
    required String title,
    required this.kobo,
    required this.type,
    required this.category,
    required DateTime date,
  }) : id = _nextId++,
       title = title.trim(),
       date = DateTime(date.year, date.month, date.day) {
    if (!type.categories.contains(category)) {
      throw ArgumentError('Choose a valid category for ${type.label}.');
    }
    if (this.title.isEmpty) throw ArgumentError('Enter a title.');
    if (kobo <= BigInt.zero) throw ArgumentError('Enter a positive amount.');
  }

  static int _nextId = 1;
  final int id;
  final String title;
  final BigInt kobo;
  final TransactionType type;
  final Category category;
  final DateTime date;

  bool get isIncome => type == TransactionType.income;
}
