import 'package:material_ui/material_ui.dart';

import 'components.dart';
import 'course.dart';

class GpaTab extends StatefulWidget {
  const GpaTab({super.key});

  @override
  State<GpaTab> createState() => _GpaTabState();
}

class _GpaTabState extends State<GpaTab> with AutomaticKeepAliveClientMixin {
  final form = GlobalKey<FormState>();
  final units = TextEditingController();
  final courses = <Course>[];
  String grade = 'A';

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    units.dispose();
    super.dispose();
  }

  void add() {
    if (!form.currentState!.validate()) return;
    final course = Course(BigInt.parse(units.text.trim()), grade);
    FocusScope.of(context).unfocus();
    form.currentState!.reset();
    units.clear();
    setState(() => courses.add(course));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final summary = Summary(courses);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: courses.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultPanel(
                label: 'Result out of 5.00',
                icon: Icons.school_outlined,
                value: summary.result,
                caption: courses.isEmpty
                    ? 'Add a course to calculate.'
                    : '${summary.points} weighted points ÷ ${summary.credits} credits',
              ),
              gap,
              const Text(
                'Enter one semester’s courses for GPA or all semesters’ '
                'courses together for CGPA.',
                style: TextStyle(height: 1.45, color: ink),
              ),
              gap,
              Panel(
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Pair(
                        TextFormField(
                          controller: units,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Credit units', errorMaxLines: 4,
                          ),
                          validator: creditError,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          onFieldSubmitted: (_) => add(),
                        ),
                        Choice('Grade', grades.keys, grade,
                            (next) => setState(() => grade = next)),
                      ),
                      gap,
                      FilledButton.icon(
                        onPressed: add,
                        icon: const Icon(Icons.add),
                        label: const Text('Add course'),
                      ),
                    ],
                  ),
                ),
              ),
              gap,
              if (courses.isNotEmpty)
                Text('Courses (${courses.length})',
                    style: Theme.of(context).textTheme.titleMedium),
            ],
          );
        }
        final course = courses[index - 1];
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Panel(
            child: Row(children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFE9EDFF),
                foregroundColor: accent,
                child: Text(course.grade),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Course $index',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${course.credits} × ${grades[course.grade]} = '
                        '${course.points} points'),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove course $index',
                onPressed: () => setState(() => courses.remove(course)),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ]),
          ),
        );
      },
    );
  }
}
