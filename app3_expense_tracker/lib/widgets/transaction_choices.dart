import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import 'style.dart';

/// Use one column when text scaling leaves too little room for two options.
class TransactionChoices<T extends Enum> extends StatelessWidget {
  const TransactionChoices({
    super.key,
    required this.options,
    required this.label,
    required this.value,
    required this.onSelect,
    this.segmented = false,
  });
  final List<T> options;
  final String Function(T) label;
  final T? value;
  final ValueChanged<T> onSelect;
  final bool segmented;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final gap = segmented ? 0.0 : 12.0;
      final scaled = MediaQuery.textScalerOf(context).scale(16);
      final columns =
          box.maxWidth >= (scaled * 5.3 + (segmented ? 28 : 48)) * 2 + gap
          ? 2
          : 1;
      final radius = BorderRadius.circular(10);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: segmented ? const Color(0xFFDFE9F9) : Colors.white,
          borderRadius: radius,
        ),
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final option in options)
              SizedBox(
                width: (box.maxWidth - gap * (columns - 1)) / columns,
                child: Semantics(
                  selected: value == option,
                  button: true,
                  child: Material(
                    color: value == option
                        ? (segmented ? blue : paleBlue)
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: radius,
                      side: segmented
                          ? BorderSide.none
                          : BorderSide(
                              width: value == option ? 2 : 1,
                              color: value == option ? blue : border,
                            ),
                    ),
                    child: InkWell(
                      borderRadius: radius,
                      onTap: () => onSelect(option),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 50),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: segmented
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                label(option),
                                style: TextStyle(
                                  fontSize: segmented ? 18 : 16,
                                  color: segmented && option == value
                                      ? Colors.white
                                      : navy,
                                  fontWeight: option == value
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            if (!segmented && option == value)
                              const Icon(Icons.check, color: blue, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class CategoryField extends FormField<Category> {
  CategoryField({super.key, required ValueChanged<Category> onSelect})
    : super(
        validator: (value) => value == null ? 'Select a category.' : null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        builder: (field) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TransactionChoices<Category>(
              options: Category.values,
              label: (c) => c.label,
              value: field.value,
              onSelect: (category) {
                field.didChange(category);
                onSelect(category);
              },
            ),
            if (field.hasError)
              Text(field.errorText!, style: const TextStyle(color: red)),
          ],
        ),
      );
}
