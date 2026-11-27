import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'panels.dart';

class ChoiceRow extends StatelessWidget {
  const ChoiceRow(
    this.labels,
    this.selected,
    this.onChanged, {
    super.key,
    this.fill = false,
    this.strong = false,
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  final bool fill;
  final bool strong;
  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    final chips = List.generate(
      labels.length,
      (i) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 4),
        child: Material(
          color: i == selected ? (strong ? p.blue : p.blueBg) : p.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: i == selected ? p.blue.withValues(alpha: .28) : p.line,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            selected: i == selected,
            button: true,
            child: InkWell(
              onTap: () => onChanged(i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: fill ? 3 : 11,
                  ),
                  child: Center(
                    child: Label(
                      labels[i],
                      size: 11,
                      lines: 1,
                      color: i == selected
                          ? (strong
                                ? Theme.of(c).colorScheme.onPrimary
                                : p.blue)
                          : p.muted,
                      bold: i == selected,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return fill
        ? Row(children: [for (final chip in chips) Expanded(child: chip)])
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: chips),
          );
  }
}
