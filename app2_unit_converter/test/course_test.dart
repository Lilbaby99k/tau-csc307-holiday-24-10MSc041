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

  test('Four terms through 200 Level use original points and units', () {
    final courses = <Course>[];
    void add(int term, int units, String grade) {
      courses.add(Course(BigInt.from(units), grade, term: term));
    }

    // Group units by grade to reproduce 88/19, 83/18, 76/20, 90/21.
    add(0, 12, 'A');
    add(0, 7, 'B');
    add(1, 11, 'A');
    add(1, 7, 'B');
    add(2, 16, 'B');
    add(2, 4, 'C');
    add(3, 6, 'A');
    add(3, 15, 'B');
    add(4, 3, 'F');
    expect(throughTerm(courses, 0).result, '4.63');
    expect(throughTerm(courses, 1).result, '4.62');
    expect(throughTerm(courses, 2).result, '4.33');
    final end = throughTerm(courses, 3);
    expect(end.points, BigInt.from(337));
    expect(end.credits, BigInt.from(78));
    expect(end.result, '4.32');
    expect(throughTerm(courses, 4).result, '4.16');
  });

  test('Unequal semesters combine to 3.67 and update after removal', () {
    final all = [
      ...first,
      for (final c in second) Course(c.credits, c.grade, term: 1),
    ];
    expect(throughTerm(all, 1).result, '3.67');
    all.removeLast();
    expect(throughTerm(all, 1).result, '4.13');
  });
}
