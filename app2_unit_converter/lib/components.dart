import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF152344);
const accent = Color(0xFF304DB6);
const line = Color(0xFFD9DFED);
const gap = SizedBox(height: 18);

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

class ResultPanel extends StatelessWidget {
  const ResultPanel({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
  });

  final String label;
  final String? value;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [ink, Color(0xFF273F83)],
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 21, color: const Color(0xFF85E9DA)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600,
                )),
              ),
            ]),
            const SizedBox(height: 12),
            Text(value ?? '—', style: const TextStyle(
              fontSize: 34, fontWeight: FontWeight.w700, color: Colors.white,
            )),
            const SizedBox(height: 6),
            Text(caption, style: const TextStyle(
              color: Color(0xFFD4DEFF), height: 1.4,
            )),
          ],
        ),
      ),
    );
  }
}

class Choice extends StatelessWidget {
  const Choice(this.label, this.options, this.value, this.select, {super.key});
  final String label;
  final Iterable<String> options;
  final String value;
  final ValueChanged<String> select;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          key: ValueKey(label),
          isExpanded: true,
          isDense: true,
          value: value,
          items: [
            for (final option in options)
              DropdownMenuItem(value: option, child: Text(option)),
          ],
          onChanged: (next) {
            if (next != null) select(next);
          },
        ),
      ),
    );
  }
}

class Pair extends StatelessWidget {
  const Pair(this.first, this.second, {super.key});
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth < 260 || MediaQuery.textScalerOf(context).scale(16) > 20) {
        return Column(children: [first, gap, second]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: 12),
          Expanded(child: second),
        ],
      );
    });
  }
}
