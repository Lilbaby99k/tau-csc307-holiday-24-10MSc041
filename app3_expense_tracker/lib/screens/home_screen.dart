import 'package:material_ui/material_ui.dart';

import '../models/ledger.dart';
import '../models/transaction.dart';
import '../widgets/balance_header.dart';
import '../widgets/filters.dart';
import '../widgets/style.dart';
import '../widgets/transaction_row.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _ledger = Ledger();
  TransactionType? _type;
  Category? _category;

  void _filterByType(TransactionType? type) {
    setState(() {
      _type = type;
      if (type != null && !type.categories.contains(_category)) {
        _category = null;
      }
    });
  }

  Future<void> _add() async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final entry = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (!mounted || entry == null) return;
    setState(() => _ledger.add(entry));
  }

  void _delete(Transaction entry) {
    setState(() => _ledger.remove(entry));
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(14, 4, 14, 0),
          persist: false,
          duration: const Duration(seconds: 6),
          content: Text(
            '${entry.title} deleted',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (mounted) setState(() => _ledger.add(entry));
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _ledger.visible(type: _type, category: _category);
    return Scaffold(
      backgroundColor: paleBlue,
      body: SafeArea(
        bottom: false,
        child: ColoredBox(
          color: Colors.white,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: entries.isEmpty ? 2 : entries.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BalanceHeader(_ledger),
                    Filters(
                      type: _type,
                      category: _category,
                      onType: _filterByType,
                      onCategory: (value) => setState(() => _category = value),
                    ),
                  ],
                );
              }
              if (entries.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 40,
                    horizontal: 20,
                  ),
                  child: Text(
                    _ledger.isEmpty
                        ? 'No transactions yet'
                        : 'No transactions match these filters.',
                    style: const TextStyle(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              final entry = entries[index - 1];
              return Dismissible(
                key: ValueKey(entry.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 18),
                  child: const Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                onDismissed: (_) => _delete(entry),
                child: TransactionRow(entry),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: ColoredBox(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: PrimaryAction('Add transaction', _add, add: true),
        ),
      ),
    );
  }
}
