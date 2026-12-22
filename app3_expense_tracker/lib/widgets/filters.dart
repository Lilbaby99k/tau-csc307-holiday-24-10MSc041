import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import 'style.dart';

class Filters extends StatelessWidget {
  const Filters({
    super.key,
    required this.type,
    required this.category,
    required this.onType,
    required this.onCategory,
  });
  final TransactionType? type;
  final Category? category;
  final ValueChanged<TransactionType?> onType;
  final ValueChanged<Category?> onCategory;

  @override
  Widget build(BuildContext context) {
    final types = _Menu<TransactionType>(
      all: 'All types',
      values: TransactionType.values,
      label: (t) => t.label,
      value: type,
      onChanged: onType,
    );
    final categories = _Menu<Category>(
      all: 'All categories',
      values: type?.categories ?? Category.values,
      label: (c) => c.label,
      value: category,
      onChanged: onCategory,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(pageInset, 17, pageInset, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Transactions',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth <
                  2 * (46 + MediaQuery.textScalerOf(context).scale(15) * 6.5) +
                      10) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [types, const SizedBox(height: 8), categories],
                );
              }
              return Row(
                children: [
                  Expanded(child: types),
                  const SizedBox(width: 12),
                  Expanded(child: categories),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Menu<T> extends StatelessWidget {
  const _Menu({
    required this.all,
    required this.values,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String all;
  final List<T> values;
  final String Function(T) label;
  final T? value;
  final ValueChanged<T?> onChanged;
  @override
  Widget build(BuildContext context) {
    final active = value != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: active ? paleBlue : Colors.white,
        border: Border.all(color: active ? blue : border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          key: Key(all),
          value: value,
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          hint: Text(all, style: const TextStyle(color: navy)),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: navy,
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: navy, size: 20),
          borderRadius: BorderRadius.circular(12),
          items: [
            DropdownMenuItem<T>(value: null, child: Text(all)),
            for (final item in values)
              DropdownMenuItem<T>(value: item, child: Text(label(item))),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
