import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF111727)
        : const Color(0xFFF6F7FB);
    final surface = isDark ? const Color(0xFF1C253D) : Colors.white;
    final ink = isDark ? const Color(0xFFF0F5FF) : const Color(0xFF19223B);
    final muted = isDark ? const Color(0xFFBCC8DF) : const Color(0xFF545D72);
    final accent = isDark ? const Color(0xFFA5BEFF) : const Color(0xFF315AA4);
    final tint = isDark ? const Color(0xFF304676) : const Color(0xFFE9EFFE);
    final border = isDark ? const Color(0xFF38435C) : const Color(0xFFDDE1EA);
    final colors =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          primary: accent,
          primaryContainer: tint,
          surface: surface,
          onSurface: ink,
          onSurfaceVariant: muted,
        );
    final base = ThemeData(useMaterial3: true, colorScheme: colors);
    final text = base.textTheme;
    return base.copyWith(
      scaffoldBackgroundColor: background,
      dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border),
        ),
      ),
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: text.titleMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.bold),
        bodyMedium: text.bodyMedium?.copyWith(color: muted),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? accent : border,
        ),
        thumbColor: WidgetStatePropertyAll(surface),
      ),
    );
  }
}
