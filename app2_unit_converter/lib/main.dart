import 'package:material_ui/material_ui.dart';

import 'components.dart';
import 'converter_tab.dart';
import 'gpa_tab.dart';

void main() => runApp(const CalculatorApp());

const _title = 'Smart Unit & CGPA Calculator';

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _title,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
        colorScheme: ColorScheme.fromSeed(seedColor: accent).copyWith(
          primary: accent,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: ink,
          onSurfaceVariant: muted,
          error: problem,
        ),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: wash,
          hintStyle: const TextStyle(color: muted, fontWeight: FontWeight.w400),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          enabledBorder: fieldBorder(line),
          focusedBorder: fieldBorder(accent),
          errorBorder: fieldBorder(problem),
          focusedErrorBorder: fieldBorder(problem),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 50),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const DefaultTabController(
        length: 2,
        child: Scaffold(body: SafeArea(child: _CalculatorHome())),
      ),
    );
  }
}

class _CalculatorHome extends StatelessWidget {
  const _CalculatorHome();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: LayoutBuilder(
          builder: (context, box) {
            final compact = box.maxHeight < 490;
            final shortLabels = box.maxWidth < 345 || largeText(context);
            return Column(
              children: [
                if (!compact)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calculate_outlined,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 11),
                        const Expanded(
                          child: Text(
                            _title,
                            style: TextStyle(
                              color: ink,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.45,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(4),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E9F4),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: TabBar(
                    onTap: (_) => FocusScope.of(context).unfocus(),
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x140E1B42),
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    dividerColor: Colors.transparent,
                    labelColor: accent,
                    unselectedLabelColor: const Color(0xFF475473),
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    tabs: [
                      for (final label in [
                        shortLabels ? 'Converter' : 'Unit Converter',
                        shortLabels ? 'GPA / CGPA' : 'Quick GPA / CGPA',
                      ])
                        Tab(
                          height: 48,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(label),
                          ),
                        ),
                    ],
                  ),
                ),
                const Expanded(
                  child: TabBarView(children: [ConverterTab(), GpaTab()]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
