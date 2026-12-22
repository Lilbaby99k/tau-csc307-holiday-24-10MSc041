import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF15203B);
const muted = Color(0xFF53617B);
const accent = Color(0xFF3D49C6);
const line = Color(0xFFD2D9E9);
const wash = Color(0xFFF8F9FD);
const mint = Color(0xFF9AF4DC);
const problem = Color(0xFFAB2944);
const gap = SizedBox(height: 16);
const smallGap = SizedBox(height: 8);
const heading = TextStyle(
  color: ink,
  fontSize: 17,
  fontWeight: FontWeight.w700,
);
const detail = TextStyle(color: muted, fontSize: 13, height: 1.4);
const fieldStyle = TextStyle(
  color: ink,
  fontWeight: FontWeight.w600,
  fontSize: 16,
);
const resultLabel = TextStyle(
  color: mint,
  fontWeight: FontWeight.w600,
  fontSize: 14,
);
const resultNote = TextStyle(
  color: Color(0xFFE0E6FF),
  fontSize: 13,
  height: 1.35,
);

bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 19;

OutlineInputBorder fieldBorder(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(13),
  borderSide: BorderSide(color: color, width: color == line ? 1 : 1.6),
);

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = 16});
  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE1E6F2)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F1B42),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Keep the graphic decorative so screen readers announce only the numbers.
class ResultPanel extends StatelessWidget {
  const ResultPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF152653), Color(0xFF3445AB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: CustomPaint(
            painter: const _Contours(),
            child: Padding(padding: const EdgeInsets.all(18), child: child),
          ),
        ),
      ),
    );
  }
}

class _Contours extends CustomPainter {
  const _Contours();

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0x339AF4DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final w = size.width;
    for (var i = 0; i < 17; i++) {
      final d = i * 5.0;
      final curve = Path()
        ..moveTo(w - 185 + d, -8)
        ..cubicTo(w - 64, 30 + d, w - 112 + d, 100 - d, w + 8, 110 - d);
      canvas.drawPath(curve, pen);
    }
  }

  @override
  bool shouldRepaint(_Contours oldDelegate) => false;
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, this.child, {super.key});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: const TextStyle(
              color: muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        smallGap,
        Semantics(label: label, child: child),
      ],
    );
  }
}

class Choice extends StatelessWidget {
  const Choice(
    this.label,
    this.options,
    this.value,
    this.select, {
    super.key,
    this.icon,
    this.error,
  });
  final String label;
  final Iterable<String> options;
  final String? value;
  final ValueChanged<String> select;
  final IconData? icon;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return FieldLabel(
      label,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: error == null ? line : problem),
              color: wash,
              borderRadius: BorderRadius.circular(13),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: ValueKey(label),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                isExpanded: true,
                borderRadius: BorderRadius.circular(14),
                dropdownColor: Colors.white,
                style: fieldStyle,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: muted,
                ),
                itemHeight: null,
                menuMaxHeight: 380,
                hint: const Text('Select', style: TextStyle(color: muted)),
                value: value,
                items: [
                  for (final option in options)
                    DropdownMenuItem(
                      value: option,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            if (icon != null && !largeText(context)) ...[
                              Icon(icon, size: 20, color: accent),
                              const SizedBox(width: 9),
                            ],
                            Expanded(child: Text(option)),
                          ],
                        ),
                      ),
                    ),
                ],
                onChanged: (next) {
                  if (next != null) select(next);
                },
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error!,
                style: const TextStyle(color: problem, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class Pair extends StatelessWidget {
  const Pair(this.first, this.second, {super.key, this.between});
  final Widget first;
  final Widget second;
  final Widget? between;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 250 || largeText(context)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              if (between == null) gap else Center(child: between),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            if (between == null)
              const SizedBox(width: 12)
            else
              Padding(padding: const EdgeInsets.only(top: 26), child: between),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
