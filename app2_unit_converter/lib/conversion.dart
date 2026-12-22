enum Category {
  temperature('Temperature', ['°C', '°F']),
  length('Length', ['m', 'cm', 'ft']),
  weight('Weight', ['kg', 'lb']);

  const Category(this.label, this.units);
  final String label;
  final List<String> units;

  String? error(String? text) {
    if (text == null || text.trim().isEmpty) return 'Enter a value.';
    final number = double.tryParse(text);
    if (number == null || !number.isFinite) return 'Enter a finite number.';
    if (number < 0 && this != Category.temperature)
      return 'Use zero or a positive value.';
    return null;
  }

  double convert(double value, String from, String to) {
    if (from == to) return value;
    switch (this) {
      case Category.temperature:
        return from == '°C' ? value * 1.8 + 32 : (value - 32) / 1.8;
      case Category.length:
        const metres = {'m': 1.0, 'cm': 0.01, 'ft': 0.3048};
        return value * metres[from]! / metres[to]!;
      case Category.weight:
        return from == 'lb' ? value * 0.45359237 : value / 0.45359237;
    }
  }
}

String displayValue(double value) {
  if (value == 0) return '0';
  if (value.abs() < 0.00001 || value.abs() >= 1e9) {
    return value.toStringAsExponential(5);
  }
  return value.toStringAsFixed(5).replaceFirst(RegExp(r'\.?0+$'), '');
}
