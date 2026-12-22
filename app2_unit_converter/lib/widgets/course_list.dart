import 'package:material_ui/material_ui.dart';

import '../components.dart';
import '../course.dart';

class CourseList extends StatelessWidget {
  const CourseList(this.courses, this.onRemove, {super.key});
  final List<Course> courses;
  final ValueChanged<Course> onRemove;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return const Text(
        'No courses in this semester.',
        style: detail,
        textAlign: TextAlign.center,
      );
    }
    return Panel(
      padding: 12,
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = largeText(context) || box.maxWidth < 265;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                child: Text('Courses (${courses.length})', style: heading),
              ),
              if (!compact)
                const Row(
                  children: [
                    Expanded(
                      child: Center(child: Text('#', style: detail)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Center(child: Text('Units', style: detail)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Center(child: Text('Grade', style: detail)),
                    ),
                    Expanded(
                      flex: 2,
                      child: Center(child: Text('Points', style: detail)),
                    ),
                    SizedBox(width: 48),
                  ],
                ),
              for (var i = 0; i < courses.length; i++) ...[
                const Divider(color: Color(0xFFE2E7F1), height: 12),
                _CourseRow(courses[i], i + 1, compact, onRemove),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow(this.course, this.number, this.compact, this.onRemove);
  final Course course;
  final int number;
  final bool compact;
  final ValueChanged<Course> onRemove;

  @override
  Widget build(BuildContext context) {
    final remove = IconButton(
      tooltip: 'Remove course $number',
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      onPressed: () => onRemove(course),
      icon: const Icon(Icons.delete_outline_rounded, size: 21, color: problem),
    );
    if (compact) {
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Course $number · ${course.grade}', style: fieldStyle),
                Text(
                  '${course.credits} units × ${grades[course.grade]} = '
                  '${course.points} points',
                  style: detail,
                ),
              ],
            ),
          ),
          remove,
        ],
      );
    }
    final failed = course.grade == 'F';
    return Row(
      children: [
        Expanded(
          child: Center(child: Text('$number', style: detail)),
        ),
        Expanded(
          flex: 2,
          child: Center(
            child: Text(
              '${course.credits}',
              semanticsLabel: '${course.credits} units',
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Center(
            child: Container(
              alignment: Alignment.center,
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                color: failed
                    ? const Color(0xFFFFEBEE)
                    : const Color(0xFFEBEDFF),
              ),
              child: Text(
                course.grade,
                semanticsLabel: 'Grade ${course.grade}',
                style: fieldStyle.copyWith(color: failed ? problem : accent),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Center(
            child: Text(
              '${course.points}',
              semanticsLabel: '${course.points} points',
              style: fieldStyle,
            ),
          ),
        ),
        remove,
      ],
    );
  }
}
