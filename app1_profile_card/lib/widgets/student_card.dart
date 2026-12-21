import 'package:material_ui/material_ui.dart';

import '../profile.dart';

class StudentCard extends StatelessWidget {
  const StudentCard({
    super.key,
    required this.data,
    required this.edit,
    required this.copy,
  });
  final Profile data;
  final ValueChanged<Field> edit;
  final ValueChanged<Field> copy;

  String get initials => data[Field.fullName]!
      .trim()
      .split(RegExp(r'\s+'))
      .take(3)
      .map((part) => part.characters.first.toUpperCase())
      .join();

  Widget avatar(BuildContext context, double radius) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.primary,
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            initials,
            style: TextStyle(
              fontSize: radius * 0.65,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void expand(BuildContext context, {bool photo = false}) {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(photo ? 'Profile initials' : 'Student ID'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: avatar(context, photo ? 70 : 42)),
            const SizedBox(height: 12),
            for (final f in Field.values.where(
              (field) => !field.contact && (!photo || field == Field.fullName),
            ))
              TextButton(
                onPressed: () {
                  Navigator.pop(dialog);
                  edit(f);
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.label,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            data[f]!,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.edit_outlined, size: 18),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    Widget detail(Field f) => Tooltip(
      message: 'Edit ${f.label.toLowerCase()}',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => edit(f),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(f.label, style: text.bodyMedium),
              const SizedBox(height: 3),
              Text(
                data[f]!,
                style: f == Field.bio ? text.bodyLarge : text.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
    final portrait = Tooltip(
      message: 'View initials',
      child: InkWell(
        onTap: () => expand(context, photo: true),
        customBorder: const CircleBorder(),
        child: avatar(context, 35),
      ),
    );
    Widget copyable(Field f, String label, TextStyle? style) => Tooltip(
      message: 'Copy ${f.label.toLowerCase()}',
      child: InkWell(
        onTap: () => copy(f),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(label, style: style),
        ),
      ),
    );
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        copyable(Field.fullName, data[Field.fullName]!, text.headlineSmall),
        copyable(
          Field.matric,
          'Matric no.  ${data[Field.matric]}',
          text.bodyMedium,
        ),
      ],
    );
    return Card(
      child: InkWell(
        onTap: () => expand(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked =
                  constraints.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(16) > 19;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'STUDENT ID',
                          style: text.labelLarge?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'View or edit student ID',
                        onPressed: () => expand(context),
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  if (stacked) ...[
                    portrait,
                    const SizedBox(height: 8),
                    identity,
                  ] else
                    Row(
                      children: [
                        portrait,
                        const SizedBox(width: 14),
                        Expanded(child: identity),
                      ],
                    ),
                  const Divider(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 14,
                      runSpacing: 8,
                      children: [detail(Field.department), detail(Field.level)],
                    ),
                  ),
                  const Divider(height: 24),
                  SizedBox(width: double.infinity, child: detail(Field.bio)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
