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
  int selected = 0;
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
    final course = Course(BigInt.parse(units.text.trim()), grade, term: selected);
    FocusScope.of(context).unfocus();
    units.clear();
    form.currentState!.reset();
    setState(() => courses.add(course));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final current = courses.where((c) => c.term == selected).toList();
    final semester = Summary(current);
    final summary = throughTerm(courses, selected);
    final included = courses.where((c) => c.term <= selected)
        .map((c) => c.term).toSet().toList()..sort();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: current.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Choice('Level and semester', terms, terms[selected], (next) {
                if (next == terms[selected]) return;
                FocusScope.of(context).unfocus();
                units.clear();
                form.currentState?.reset();
                setState(() => selected = terms.indexOf(next));
              }),
              gap,
              ResultPanel(
                label: 'CGPA out of 5.00',
                icon: Icons.school_outlined,
                value: summary.result,
                caption: summary.result == null
                    ? 'Add a course to calculate.'
                    : '${summary.points} points ÷ ${summary.credits} units'
                      '\nThrough ${terms[selected]}',
              ),
              const SizedBox(height: 8),
              if (included.isNotEmpty)
                ListTileTheme(
                  data: const ListTileThemeData(tileColor: Colors.white),
                  child: ExpansionTile(
                    backgroundColor: Colors.white,
                    collapsedBackgroundColor: Colors.white,
                    textColor: ink,
                    collapsedTextColor: ink,
                    iconColor: accent,
                    collapsedIconColor: accent,
                    tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                    childrenPadding: const EdgeInsets.symmetric(horizontal: 12),
                    title: const Text('Semesters included'),
                    children: [
                      for (final term in included)
                        _SemesterRow(terms[term],
                            Summary(courses.where((c) => c.term == term))),
                    ],
                  ),
                ),
              const Text(
                'CGPA includes only courses entered up to this semester. '
                'Select another semester to add or review its courses.',
                style: TextStyle(height: 1.4, color: ink),
              ),
              gap,
              Panel(
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Semester GPA   ${semester.result ?? "—"}',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(current.isEmpty
                          ? 'No courses in this semester.'
                          : '${semester.points} points ÷ ${semester.credits} units'),
                      gap,
                      Pair(
                        TextFormField(
                          controller: units,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Credit units', errorMaxLines: 4,
                          ),
                          validator: creditError,
                          autovalidateMode: AutovalidateMode.disabled,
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
              if (current.isNotEmpty)
                Text('Courses (${current.length})',
                    style: Theme.of(context).textTheme.titleMedium),
            ],
          );
        }
        final course = current[index - 1];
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

class _SemesterRow extends StatelessWidget {
  const _SemesterRow(this.label, this.summary);
  final String label;
  final Summary summary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            Text('${summary.points} points ÷ ${summary.credits} units'),
          ],
        )),
        Text('GPA ${summary.result}', style: const TextStyle(
          color: accent, fontWeight: FontWeight.bold,
        )),
      ]),
    );
  }
}
