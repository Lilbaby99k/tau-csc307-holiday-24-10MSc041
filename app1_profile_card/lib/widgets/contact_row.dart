import 'package:material_ui/material_ui.dart';

class ContactRow extends StatelessWidget {
  const ContactRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
    this.onEdit,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap, onEdit;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      trailing: onEdit == null
          ? null
          : IconButton(
              tooltip: 'Edit $label',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 19),
            ),
      tileColor: theme.colorScheme.surface,
      textColor: theme.colorScheme.onSurface,
      iconColor: theme.colorScheme.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      horizontalTitleGap: 10,
      minLeadingWidth: 38,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: theme.colorScheme.primary, size: 20),
      ),
      title: Text(label, style: theme.textTheme.bodyMedium),
      subtitle: Text(
        value ?? 'Not provided',
        style: theme.textTheme.titleMedium,
      ),
    );
  }
}
