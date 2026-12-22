import 'package:material_ui/material_ui.dart';

import '../components.dart';
import '../course.dart';

class AcademicResults extends StatelessWidget {
  const AcademicResults({
    super.key,
    required this.term,
    required this.courses,
    required this.current,
    required this.expanded,
    required this.onToggle,
  });

  final int term;
  final List<Course> courses;
  final Summary current;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final total = throughTerm(courses, term);
    final included =
        courses.where((c) => c.term <= term).map((c) => c.term).toSet().toList()
          ..sort();
    final cumulative = _Score('CGPA', total);
    final semester = _Score('Semester GPA', current);
    return ResultPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth < 270 || largeText(context)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [cumulative, gap, semester],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cumulative),
                  const SizedBox(width: 12),
                  Expanded(child: semester),
                ],
              );
            },
          ),
          const Divider(color: Color(0x44FFFFFF), height: 24),
          if (included.isEmpty)
            const Text('Add a course to calculate.', style: resultNote)
          else ...[
            Text('CGPA through ${terms[term]}', style: resultNote),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          expanded
                              ? 'Hide semester totals'
                              : 'Show semester totals',
                          style: resultLabel,
                        ),
                      ),
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        color: mint,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (expanded)
              for (final id in included)
                _Breakdown(id, Summary(courses.where((c) => c.term == id))),
          ],
        ],
      ),
    );
  }
}

class _Score extends StatelessWidget {
  const _Score(this.title, this.score);
  final String title;
  final Summary score;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: resultLabel),
        const SizedBox(height: 5),
        Wrap(
          spacing: 5,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              score.result ?? '—',
              key: ValueKey('score-$title'),
              style: const TextStyle(
                fontSize: 32,
                color: Colors.white,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const Text('/ 5.00', style: resultNote),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          score.result == null
              ? 'No courses'
              : '${score.points} pts ÷ ${score.credits} units',
          style: resultNote,
        ),
      ],
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown(this.id, this.score);
  final int id;
  final Summary score;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            terms[id],
            style: resultNote.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            '${score.points} points ÷ ${score.credits} units = ${score.result}',
            style: resultNote,
          ),
        ],
      ),
    );
  }
}
