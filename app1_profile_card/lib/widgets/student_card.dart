import 'package:flutter/material.dart';

class StudentCard extends StatelessWidget {
  const StudentCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final avatar = CircleAvatar(
      radius: 35,
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.primary,
      child: const FittedBox(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'ADO',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Adewumi David Oluwadarasimi', style: text.headlineSmall),
        const SizedBox(height: 4),
        Text('Matric no.  24/10MSc041', style: text.bodyMedium),
      ],
    );

    Widget detail(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodyMedium),
        const SizedBox(height: 3),
        Text(value, style: text.titleMedium),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Give the name the full card width when the text needs more room.
            final stacked =
                constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(16) > 19;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STUDENT ID',
                  style: text.labelLarge?.copyWith(color: colors.primary),
                ),
                const SizedBox(height: 16),
                if (stacked) ...[
                  avatar,
                  const SizedBox(height: 12),
                  identity,
                ] else
                  Row(
                    children: [
                      avatar,
                      const SizedBox(width: 14),
                      Expanded(child: identity),
                    ],
                  ),
                const Divider(height: 36),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      detail('Department', 'Computer Science'),
                      detail('Level', '300 Level'),
                    ],
                  ),
                ),
                const Divider(height: 36),
                Text('Short bio', style: text.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  'I enjoy building websites and learning how software works.',
                  style: text.bodyLarge,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
