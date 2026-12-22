import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/money.dart';
import 'style.dart';

/// Insert grouping separators for keypad input without changing its value.
/// Keep malformed pasted text visible so validation can explain the error.
class AmountFormatter extends TextInputFormatter {
  static final _partial = RegExp(r'^[0-9]+(?:\.[0-9]{0,2})?$');
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed || !newValue.selection.isCollapsed) {
      return newValue;
    }
    final previous = oldValue.text;
    final text = newValue.text;
    if (text.contains(',') &&
        (text.length - previous.length).abs() > 1 &&
        parseKobo(text) == null) {
      return newValue;
    }
    final raw = text.replaceAll(',', '');
    if (!_partial.hasMatch(raw) ||
        text.startsWith(',') ||
        text.contains(',,')) {
      return newValue;
    }
    final parts = raw.split('.');
    final formatted = [groupDigits(parts.first), ...parts.skip(1)].join('.');
    final offset = newValue.selection.extentOffset;
    if (offset < 0 || offset > text.length) return newValue;
    final suffix = text.substring(offset).replaceAll(',', '').length;
    var caret = formatted.length;
    for (var count = 0; count < suffix && caret > 0;) {
      caret--;
      if (formatted[caret] != ',') count++;
    }
    // Backspace over a separator should move the caret past it.
    if (previous.length == text.length + 1 &&
        previous[offset] == ',' &&
        caret > 0 &&
        formatted[caret - 1] == ',') {
      caret--;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: caret),
    );
  }
}

class AmountField extends StatelessWidget {
  const AmountField({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context).width < 355 ? 44.0 : 54.0;
    final style = TextStyle(
      fontSize: size,
      color: navy,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.5,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Amount',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('₦', style: style),
            Expanded(
              child: TextFormField(
                key: const Key('amount'),
                controller: controller,
                style: style,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [AmountFormatter()],
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: '0.00',
                  hintStyle: TextStyle(color: Color(0xFF53678C)),
                  errorMaxLines: 4,
                ),
                validator: (value) => parseKobo(value ?? '') == null
                    ? 'Enter an amount above zero with up to 2 decimal places.'
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
