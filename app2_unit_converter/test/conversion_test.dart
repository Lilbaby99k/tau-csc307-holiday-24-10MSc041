import 'package:app2_unit_converter/conversion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Temperature accounts for the offset and accepts negative values', () {
    final t = Category.temperature;
    expect(t.convert(25, '°C', '°F'), 77);
    expect(t.convert(77, '°F', '°C'), closeTo(25, 1e-10));
    expect(t.convert(-40, '°C', '°F'), -40);
    expect(t.error('-40'), isNull);
    expect(t.convert(0, '°C', '°F'), 32);
  });

  test('Length passes through metres in both directions', () {
    final l = Category.length;
    expect(l.convert(2, 'ft', 'cm'), closeTo(60.96, 1e-10));
    expect(l.convert(60.96, 'cm', 'ft'), closeTo(2, 1e-10));
    expect(l.convert(1, 'm', 'cm'), 100);
    expect(l.convert(4, 'ft', 'ft'), 4);
  });

  test('Weight rounds only when displayed', () {
    final w = Category.weight;
    final pounds = w.convert(1, 'kg', 'lb');
    expect(displayValue(pounds), '2.20462');
    expect(w.convert(pounds, 'lb', 'kg'), closeTo(1, 1e-12));
    expect(w.convert(1, 'lb', 'kg'), 0.45359237);
    expect(displayValue(100), '100');
  });

  test('Reject invalid values and accept zero in each category', () {
    for (final category in Category.values) {
      for (final bad in ['', ' ', 'abc', 'Infinity', 'NaN', '1e999']) {
        expect(category.error(bad), isNotNull);
      }
      expect(category.error('0'), isNull);
    }
    expect(Category.length.error('-1'), isNotNull);
    expect(Category.weight.error('-1'), isNotNull);
  });
}
