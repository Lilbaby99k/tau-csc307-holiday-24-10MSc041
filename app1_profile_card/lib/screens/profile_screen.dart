import 'package:flutter/material.dart';

import '../widgets/contact_row.dart';
import '../widgets/student_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.darkMode,
    required this.onModeChanged,
  });

  final bool darkMode;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text('Student profile', style: text.headlineSmall),
                        MergeSemantics(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  'Dark mode',
                                  style: text.bodyMedium,
                                ),
                              ),
                              Switch(value: darkMode, onChanged: onModeChanged),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const StudentCard(),
                        const SizedBox(height: 16),
                        Text('Contact', style: text.titleLarge),
                        const SizedBox(height: 12),
                        const Card(
                          child: Column(
                            children: [
                              ContactRow(
                                icon: Icons.mail_outline,
                                label: 'Email',
                              ),
                              Divider(indent: 68, endIndent: 16),
                              ContactRow(
                                icon: Icons.phone_android,
                                label: 'Phone',
                              ),
                              Divider(indent: 68, endIndent: 16),
                              ContactRow(icon: Icons.code, label: 'GitHub'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
