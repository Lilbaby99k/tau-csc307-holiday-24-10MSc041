import 'package:material_ui/material_ui.dart';

const navy = Color(0xFF071839);
const blue = Color(0xFF154BC5);
const paleBlue = Color(0xFFD5E4FF);
const ink = Color(0xFF34425A);
const border = Color(0xFF8799B6);
const divider = Color(0xFFD5DFEF);
const green = Color(0xFF096428);
const red = Color(0xFFB51F21);
const pageInset = 20.0;

const months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

ThemeData trackerTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(seedColor: blue).copyWith(
    primary: blue,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: navy,
    error: red,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56),
      textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: navy,
    actionTextColor: Color(0xFFB4D4FF),
    contentTextStyle: TextStyle(color: Colors.white, fontSize: 16),
  ),
);

class PrimaryAction extends StatelessWidget {
  const PrimaryAction(
    this.label,
    this.onPressed, {
    super.key,
    this.add = false,
  });
  final String label;
  final VoidCallback onPressed;
  final bool add;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
    child: SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (add) ...[
              const Icon(Icons.add, size: 23),
              const SizedBox(width: 8),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    ),
  );
}
