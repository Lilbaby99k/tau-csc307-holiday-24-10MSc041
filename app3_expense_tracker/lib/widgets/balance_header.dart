import 'package:material_ui/material_ui.dart';

import '../models/ledger.dart';
import '../models/money.dart';
import 'style.dart';

class BalanceHeader extends StatelessWidget {
  const BalanceHeader(this.ledger, {super.key});
  final Ledger ledger;

  @override
  Widget build(BuildContext context) {
    final income = ledger.income;
    final expenses = ledger.expenses;
    return ColoredBox(
      color: paleBlue,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(pageInset, 18, pageInset, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Remaining balance',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            _MoneyText(income - expenses, size: 54),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: Color(0xFF7097DD)),
            ),
            LayoutBuilder(
              builder: (context, box) {
                final large = MediaQuery.textScalerOf(context).scale(16) > 21;
                final incoming = _Subtotal('Total income', income);
                final outgoing = _Subtotal('Total expenses', expenses);
                if (large || box.maxWidth < 275) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [incoming, const SizedBox(height: 12), outgoing],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: incoming),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.only(left: 16),
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(color: Color(0xFF7097DD)),
                          ),
                        ),
                        child: outgoing,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Subtotal extends StatelessWidget {
  const _Subtotal(this.label, this.value);
  final String label;
  final BigInt value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 3),
      _MoneyText(value, size: 27),
    ],
  );
}

/// Scale ordinary values to fit. Wrap very long totals at a readable size.
class _MoneyText extends StatelessWidget {
  const _MoneyText(this.value, {required this.size});
  final BigInt value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final amount = naira(value);
    return LayoutBuilder(
      builder: (context, box) {
        const base = TextStyle(
          fontWeight: FontWeight.w800,
          height: 1.12,
          letterSpacing: -0.6,
        );
        if (amount.length * MediaQuery.textScalerOf(context).scale(10) >
            box.maxWidth) {
          return Text(amount, style: base.copyWith(fontSize: 18));
        }
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(amount, style: base.copyWith(fontSize: size)),
        );
      },
    );
  }
}
