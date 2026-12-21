import 'package:material_ui/material_ui.dart';

import 'components.dart';
import 'conversion.dart' as units;

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab>
    with AutomaticKeepAliveClientMixin {
  final input = TextEditingController();
  units.Category category = units.Category.temperature;
  String from = '°C';
  String to = '°F';
  bool edited = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void changeCategory(String label) {
    final next = units.Category.values.firstWhere((c) => c.label == label);
    if (next == category) return;
    setState(() {
      category = next;
      from = next.units.first;
      to = next.units[1];
    });
  }

  String? validate(String? text) {
    final error = category.error(text);
    if (error != null) return error;
    final number = double.parse(text!);
    return category.convert(number, from, to).isFinite
        ? null
        : 'Result too large. Enter a smaller value.';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final valid = validate(input.text) == null;
    final value = valid
        ? category.convert(double.parse(input.text), from, to)
        : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Panel(
            child: Form(
              child: Column(children: [
                Choice('Category', units.Category.values.map((c) => c.label),
                    category.label, changeCategory),
                gap,
                TextFormField(
                  controller: input,
                  decoration: InputDecoration(
                    labelText: 'Value', suffixText: from, errorMaxLines: 3,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true, decimal: true,
                  ),
                  validator: validate,
                  autovalidateMode: edited
                      ? AutovalidateMode.always
                      : AutovalidateMode.disabled,
                  onChanged: (_) => setState(() => edited = true),
                  onFieldSubmitted: (_) => setState(() => edited = true),
                ),
                gap,
                Pair(
                  Choice('From', category.units, from,
                      (unit) => setState(() => from = unit)),
                  Choice('To', category.units, to,
                      (unit) => setState(() => to = unit)),
                ),
              ]),
            ),
          ),
          gap,
          ResultPanel(
            label: 'Conversion result',
            icon: Icons.swap_horiz_rounded,
            value: value == null ? null : '${units.displayValue(value)} $to',
            caption: valid
                ? '${input.text.trim()} $from → $to'
                : 'Enter a valid value to see the result.',
          ),
        ],
      ),
    );
  }
}
