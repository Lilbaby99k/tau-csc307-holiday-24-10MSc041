const grades = {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0};

String? creditError(String? text) {
  final input = text?.trim() ?? '';
  if (input.isEmpty) return 'Enter credit units.';
  if (!RegExp(r'^[0-9]+$').hasMatch(input) ||
      BigInt.parse(input) <= BigInt.zero) {
    return 'Enter a positive whole number.';
  }
  return null;
}

class Course {
  Course(this.credits, this.grade, {this.term = 0});
  final int term;
  final BigInt credits;
  final String grade;
  BigInt get points => credits * BigInt.from(grades[grade]!);
}

class Summary {
  Summary(Iterable<Course> courses) {
    for (final course in courses) {
      credits += course.credits;
      points += course.points;
    }
  }

  BigInt credits = BigInt.zero;
  BigInt points = BigInt.zero;

  // Round the combined fraction once, to the nearest hundredth.
  String? get result {
    if (credits == BigInt.zero) return null;
    final hundredths =
        (points * BigInt.from(100) + credits ~/ BigInt.from(2)) ~/ credits;
    return (hundredths.toInt() / 100).toStringAsFixed(2);
  }
}

// Ordered from 100 Level, first semester, through 500 Level, second semester.
final terms = [
  for (int level = 100; level <= 500; level += 100)
    for (final semester in ['1st', '2nd']) '$level Level · $semester semester',
];

Summary throughTerm(Iterable<Course> courses, int term) =>
    Summary(courses.where((course) => course.term <= term));
