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
    final icon = switch (category) {
      units.Category.temperature => Icons.thermostat_outlined,
      units.Category.length => Icons.straighten_rounded,
      units.Category.weight => Icons.scale_outlined,
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: mint, size: 21),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text('Conversion result', style: resultLabel),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  value == null ? '— $to' : '${units.displayValue(value)} $to',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: largeText(context) ? 30 : 40,
                    height: 1.12,
                  ),
                ),
                smallGap,
                Text(
                  valid
                      ? 'From ${input.text.trim()} $from'
                      : 'Enter a value in $from',
                  style: resultNote,
                ),
              ],
            ),
          ),
          gap,
          Panel(
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Convert units', style: heading),
                  gap,
                  Choice(
                    'Category',
                    units.Category.values.map((c) => c.label),
                    category.label,
                    changeCategory,
                  ),
                  gap,
                  Pair(
                    Choice(
                      'From',
                      category.units,
                      from,
                      (unit) => setState(() => from = unit),
                    ),
                    Choice(
                      'To',
                      category.units,
                      to,
                      (unit) => setState(() => to = unit),
                    ),
                    between: IconButton(
                      tooltip: 'Swap units',
                      icon: const Icon(Icons.swap_horiz_rounded, color: accent),
                      onPressed: () => setState(() {
                        final previous = from;
                        from = to;
                        to = previous;
                      }),
                    ),
                  ),
                  gap,
                  FieldLabel(
                    'Value',
                    TextFormField(
                      controller: input,
                      style: fieldStyle,
                      decoration: InputDecoration(
                        hintText: 'Enter value',
                        suffixText: from,
                        suffixStyle: fieldStyle,
                        errorMaxLines: 4,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      validator: validate,
                      autovalidateMode: edited
                          ? AutovalidateMode.always
                          : AutovalidateMode.disabled,
                      onChanged: (_) => setState(() => edited = true),
                      onFieldSubmitted: (_) => setState(() => edited = true),
                    ),
                  ),
                  gap,
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 17,
                        color: muted,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          from == to ? 'Both units are the same.' : _rule(),
                          style: detail,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _rule() {
    if (category == units.Category.temperature) {
      return from == '°C' ? '°F = (°C × 9/5) + 32' : '°C = (°F − 32) × 5/9';
    }
    final rate = category.convert(1, from, to);
    final rounded = units.displayValue(rate);
    final sign = double.parse(rounded) == rate ? '=' : '≈';
    return '1 $from $sign $rounded $to';
  }
}
