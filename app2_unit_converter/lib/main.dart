import 'package:material_ui/material_ui.dart';

import 'components.dart';
import 'converter_tab.dart';
import 'gpa_tab.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    const title = 'Smart Unit & CGPA Calculator';
    return MaterialApp(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6FC),
        colorScheme: ColorScheme.fromSeed(seedColor: accent).copyWith(
          primary: accent, onSurface: ink, surface: Colors.white,
        ),
        inputDecorationTheme: InputDecorationThemeData(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: line),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      home: DefaultTabController(
        length: 2,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: const Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ink, fontSize: 21, fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TabBar(
                      labelPadding: EdgeInsets.symmetric(horizontal: 4),
                      labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      tabs: [
                        Tab(text: 'Unit Converter'),
                        Tab(text: 'Quick GPA / CGPA'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(children: [ConverterTab(), GpaTab()]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
