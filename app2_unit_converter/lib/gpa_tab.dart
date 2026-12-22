import 'package:material_ui/material_ui.dart';

import 'components.dart';
import 'course.dart';
import 'widgets/academic_results.dart';
import 'widgets/course_list.dart';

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
  String? grade;
  bool showTotals = false;
  bool submitted = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    units.dispose();
    super.dispose();
  }

  void resetEntry() {
    FocusScope.of(context).unfocus();
    units.clear();
    form.currentState?.reset();
    grade = null;
    submitted = false;
  }

  void add() {
    final valid = form.currentState!.validate();
    final chosen = grade;
    if (!valid || chosen == null) {
      setState(() => submitted = true);
      return;
    }
    final entry = Course(
      BigInt.parse(units.text.trim()),
      chosen,
      term: selected,
    );
    resetEntry();
    setState(() => courses.add(entry));
  }

  void changeSemester(String next) {
    if (next == terms[selected]) return;
    resetEntry();
    setState(() {
      showTotals = false;
      selected = terms.indexOf(next);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final current = courses.where((c) => c.term == selected).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Choice(
            'Level and semester',
            terms,
            terms[selected],
            changeSemester,
            icon: Icons.school_outlined,
          ),
          gap,
          AcademicResults(
            term: selected,
            courses: courses,
            current: Summary(current),
            expanded: showTotals,
            onToggle: () => setState(() => showTotals = !showTotals),
          ),
          gap,
          Panel(
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('New course', style: heading),
                  const SizedBox(height: 12),
                  Pair(
                    FieldLabel(
                      'Credit units',
                      TextFormField(
                        controller: units,
                        keyboardType: TextInputType.number,
                        style: fieldStyle,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: 'e.g. 3',
                          errorMaxLines: 5,
                        ),
                        validator: creditError,
                        autovalidateMode: submitted
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        onFieldSubmitted: (_) {
                          if (grade != null) add();
                        },
                      ),
                    ),
                    Choice(
                      'Grade',
                      grades.keys,
                      grade,
                      (next) => setState(() => grade = next),
                      error: submitted && grade == null
                          ? 'Select a grade.'
                          : null,
                    ),
                  ),
                  gap,
                  FilledButton.icon(
                    onPressed: add,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add course'),
                  ),
                ],
              ),
            ),
          ),
          gap,
          CourseList(
            current,
            (course) => setState(() => courses.remove(course)),
          ),
          gap,
          const Text(
            'Only entered courses count. Each semester has its own GPA. '
            'CGPA includes earlier semesters and the selected semester.',
            style: detail,
          ),
        ],
      ),
    );
  }
}
