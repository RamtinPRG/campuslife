import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../shared/localization.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/panels.dart';
import '../../shared/widgets/figcraft_icon.dart';

class MonthControls extends StatelessWidget {
  const MonthControls(
    this.shown,
    this.onMove, {
    super.key,
    this.weekly = false,
  });
  final DateTime shown;
  final ValueChanged<int> onMove;
  final bool weekly;
  @override
  Widget build(BuildContext c) {
    return Row(
      children: [
        IconButton(
          tooltip: tr(c, 'قبلی', 'Previous'),
          onPressed: () => onMove(-1),
          icon: const FigcraftIcon(CampusGlyph.chevronLeft, mirrorInRtl: true),
        ),
        Expanded(
          child: Center(
            child: Label(monthText(c, shown), bold: true, size: 13),
          ),
        ),
        IconButton(
          tooltip: tr(c, 'بعدی', 'Next'),
          onPressed: () => onMove(1),
          icon: const FigcraftIcon(CampusGlyph.chevronRight, mirrorInRtl: true),
        ),
      ],
    );
  }
}

class DateGrid extends StatelessWidget {
  const DateGrid({
    super.key,
    required this.shown,
    required this.selected,
    required this.onDay,
    this.weekly = false,
    this.weekStart = 0,
    this.markers,
  });
  final DateTime shown;
  final DateTime selected;
  final ValueChanged<DateTime> onDay;
  final bool weekly;
  final int weekStart;
  final List<int> Function(DateTime)? markers;

  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    final first = weekly ? dayOnly(shown) : monthStart(c, shown);
    final start = shiftDay(first, -((weekdayIndex(first) - weekStart) % 7));
    final weeks = weekly
        ? 1
        : (dayOnly(monthStart(c, shown, 1)).difference(dayOnly(start)).inHours /
                  24 /
                  7)
              .ceil();
    final now = DateTime.now();
    return Column(
      children: [
        Row(
          children: List.generate(
            7,
            (i) => Expanded(
              child: Center(
                child: Label(
                  weekDay(c, (i + weekStart) % 7, short: true),
                  size: 11,
                  color: p.muted,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        for (var row = 0; row < weeks; row++)
          Row(
            children: List.generate(7, (i) {
              final day = shiftDay(start, row * 7 + i);
              final selectedDay = sameDay(day, selected);
              final today = sameDay(day, now);
              final visible = weekly || monthStart(c, day) == first;
              final colors = visible
                  ? (markers?.call(day) ?? []).toSet().take(4)
                  : const <int>[];
              return Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Semantics(
                      selected: selectedDay,
                      label: dateText(c, day, year: true, dayName: true),
                      child: Material(
                        color: selectedDay
                            ? p.blue
                            : today
                            ? p.blueBg
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: visible ? () => onDay(day) : null,
                          child: SizedBox(
                            width: 38,
                            height: weekly ? 42 : 33,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Label(
                                  digits(c, monthDay(c, day)),
                                  size: 12,
                                  bold: today || selectedDay,
                                  color: selectedDay
                                      ? Theme.of(c).colorScheme.onPrimary
                                      : visible
                                      ? p.ink
                                      : p.muted.withValues(alpha: .45),
                                ),
                                SizedBox(
                                  height: 5,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (final color in colors)
                                        Container(
                                          width: 4,
                                          height: 4,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: selectedDay
                                                ? Theme.of(c)
                                                      .colorScheme
                                                      .onPrimary
                                                : p.accent(color),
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
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }
}
