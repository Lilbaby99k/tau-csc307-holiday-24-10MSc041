import 'package:material_ui/material_ui.dart';

import '../profile.dart';

class FieldEditor extends StatefulWidget {
  const FieldEditor({
    super.key,
    required this.field,
    required this.value,
    required this.save,
  });
  final Field field;
  final String value;
  final Future<void> Function(String) save;

  @override
  State<FieldEditor> createState() => _FieldEditorState();
}

class _FieldEditorState extends State<FieldEditor> {
  late String draft = widget.value;
  String? error;
  bool busy = false;

  Future<void> submit() async {
    final reason = widget.field.error(draft);
    if (reason != null) {
      setState(() => error = reason);
      return;
    }
    setState(() => busy = true);
    try {
      await widget.save(widget.field.normalize(draft));
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted)
        setState(() {
          busy = false;
          error = 'Could not save. Please try again.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text('Edit ${field.label.toLowerCase()}'),
        content: TextFormField(
          initialValue: widget.value,
          autofocus: true,
          enabled: !busy,
          minLines: field == Field.bio ? 3 : 1,
          maxLines: field == Field.bio ? 6 : 1,
          keyboardType: switch (field) {
            Field.email => TextInputType.emailAddress,
            Field.phone => TextInputType.phone,
            Field.bio => TextInputType.multiline,
            _ => TextInputType.text,
          },
          decoration: InputDecoration(
            labelText: field.label,
            border: const OutlineInputBorder(),
            errorText: error,
            errorMaxLines: 5,
            helperMaxLines: 4,
            helperText: field.contact
                ? 'Leave blank to show “Not provided”.'
                : null,
          ),
          onChanged: (v) {
            draft = v;
            if (error != null) setState(() => error = null);
          },
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(busy ? 'Saving…' : 'Save'),
          ),
        ],
      ),
    );
  }
}
