import 'package:material_ui/material_ui.dart';

import '../models/money.dart';
import '../models/transaction.dart';
import 'style.dart';

class TransactionRow extends StatelessWidget {
  const TransactionRow(this.entry, {super.key});
  final Transaction entry;

  @override
  Widget build(BuildContext context) {
    final date = entry.date;
    final amount = '${entry.isIncome ? '+' : '−'}${naira(entry.kobo)}';
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          '${entry.category.label} · ${entry.type.label}',
          style: const TextStyle(fontSize: 14, color: ink),
        ),
      ],
    );
    final price = Text(
      amount,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 17,
        color: entry.isIncome ? green : navy,
      ),
    );
    return ColoredBox(
      color: Colors.white,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: divider)),
        ),
        child: Row(
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 52),
              padding: const EdgeInsets.only(right: 12),
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: border)),
              ),
              child: Column(
                children: [
                  Text(
                    date.day.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 21,
                      height: 1.1,
                      color: blue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    months[date.month - 1].toUpperCase(),
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (date.year != DateTime.now().year)
                    Text(
                      '${date.year}',
                      style: const TextStyle(fontSize: 12, color: ink),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final scale = MediaQuery.textScalerOf(context).scale(17);
                  if (box.maxWidth < (8 + amount.length * 0.63) * scale) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [details, const SizedBox(height: 5), price],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: details),
                      const SizedBox(width: 8),
                      price,
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
