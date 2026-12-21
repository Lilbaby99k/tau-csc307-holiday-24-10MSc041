import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../profile.dart';
import '../widgets/field_editor.dart';

import 'package:material_ui/material_ui.dart';

import '../widgets/contact_row.dart';
import '../widgets/student_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.store,
    required this.darkMode,
    required this.onModeChanged,
  });

  final ProfileStore? store;
  final bool darkMode;
  final ValueChanged<bool> onModeChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Profile data = {for (final f in Field.values) f: f.initial};
  bool loading = false, failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.store != null) load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final stored = await widget.store!.read();
      if (mounted) setState(() => data = {...data, ...stored});
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> edit(Field f) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FieldEditor(
        field: f,
        value: data[f]!,
        save: (value) async {
          final updated = {...data, f: value};
          await widget.store?.write(updated);
          if (mounted) setState(() => data = updated);
        },
      ),
    );
    if (saved == true)
      message(widget.store == null ? 'Updated in preview' : 'Changes saved');
  }

  Future<void> copy(Field f) async {
    try {
      await Clipboard.setData(ClipboardData(text: data[f]!));
      message('${f.label} copied');
    } catch (_) {
      message('Could not copy ${f.label.toLowerCase()}.');
    }
  }

  Future<void> openContact(Field f) async {
    final uri = f.destination(data[f]!);
    if (uri == null) {
      await edit(f);
      return;
    }
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // An email or phone handler may be unavailable on this device.
    }
    message('Could not open ${f.label} on this device.');
  }

  Widget contact(Field f, IconData icon) {
    final v = data[f]!;
    return ContactRow(
      icon: icon,
      label: f.label,
      value: v.isEmpty
          ? null
          : f == Field.github
          ? '@$v'
          : v,
      onTap: () => openContact(f),
      onEdit: () => edit(f),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (failed)
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: load,
            child: const Text('Could not load profile. Tap to retry.'),
          ),
        ),
      );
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
                          child: InkWell(
                            onTap: () => widget.onModeChanged(!widget.darkMode),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Dark mode',
                                    style: text.bodyMedium,
                                  ),
                                ),
                                Switch(
                                  value: widget.darkMode,
                                  onChanged: widget.onModeChanged,
                                ),
                              ],
                            ),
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
                        StudentCard(data: data, edit: edit, copy: copy),
                        const SizedBox(height: 16),
                        Text('Contact', style: text.titleLarge),
                        const SizedBox(height: 12),
                        Card(
                          child: Column(
                            children: [
                              contact(Field.email, Icons.mail_outline),
                              const Divider(indent: 64, endIndent: 16),
                              contact(Field.phone, Icons.phone_android),
                              const Divider(indent: 64, endIndent: 16),
                              contact(Field.github, Icons.code),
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
