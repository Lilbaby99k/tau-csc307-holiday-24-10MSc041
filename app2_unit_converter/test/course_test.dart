import 'package:app2_unit_converter/course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final first = [Course(BigInt.from(3), 'A'), Course(BigInt.from(2), 'C')];
  final second = [Course(BigInt.from(3), 'B'), Course(BigInt.one, 'F')];

  test('Semester and combined results use credit weights including F', () {
    expect(Summary(first).result, '4.20');
    expect(Summary(second).result, '3.00');
    final combined = Summary([...first, ...second]);
    expect(combined.points, BigInt.from(33));
    expect(combined.credits, BigInt.from(9));
    expect(combined.result, '3.67');
  });

  test('Removal distinguishes an F from an empty list', () {
    final courses = [...second]..removeAt(0);
    expect(Summary(courses).result, '0.00');
    courses.clear();
    expect(Summary(courses).result, isNull);
  });

  test('Credits must be positive whole numbers', () {
    for (final bad in ['', ' ', '-1', '0', '1.5', 'x', '1e2', 'NaN']) {
      expect(creditError(bad), isNotNull);
    }
    expect(creditError(' 3 '), isNull);
  });
}
