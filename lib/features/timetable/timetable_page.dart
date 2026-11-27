import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../academics/activity_tiles.dart';
import '../../shared/widgets/figcraft_icon.dart';

class Timetable extends ConsumerStatefulWidget {
  const Timetable({super.key, required this.onSelected});
  final ValueChanged<DateTime> onSelected;
  @override
  ConsumerState<Timetable> createState() => _TimetableState();
}

class _TimetableState extends ConsumerState<Timetable> {
  DateTime day = DateTime.now();
  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final p = Palette(c);
    final first = store.setting<int>('weekStart');
    final week = shiftDay(day, -((weekdayIndex(day) - first) % 7));
    final sessions = store.sessionsOn(day);
    final current = DateTime.now();
    final currentMinute = current.hour * 60 + current.minute;
    var lineAdded = false;
    Widget line() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            height: 7,
            width: 7,
            decoration: BoxDecoration(color: p.red, shape: BoxShape.circle),
          ),
          Expanded(child: Divider(color: p.red, height: 1, thickness: 1)),
          const SizedBox(width: 6),
          Label(
            '${tr(c, 'زمان جاری', 'Current time')} ${clock(c, currentMinute)}',
            size: 10,
            color: p.red,
          ),
        ],
      ),
    );
    final cards = <Widget>[];
    for (final item in sessions) {
      if (!lineAdded &&
          sameDay(day, current) &&
          item.number('start') >= currentMinute) {
        cards.add(line());
        lineAdded = true;
      }
      cards.addAll([SessionTile(store, item), const SizedBox(height: 12)]);
    }
    if (!lineAdded && sameDay(day, current) && sessions.isNotEmpty) {
      cards.add(line());
    }
    void move(DateTime value) {
      setState(() => day = value);
      widget.onSelected(day);
    }

    return PageList(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 85),
      children: [
        ChoiceRow(
          List.generate(7, (i) => weekDay(c, (first + i) % 7)),
          (weekdayIndex(day) - first) % 7,
          (i) => move(shiftDay(week, i)),
          fill: true,
          strong: true,
        ),
        const SizedBox(height: 12),
        if (sessions.isEmpty)
          EmptyCard(
            tr(
              c,
              'برای این روز کلاسی ثبت نشده است',
              'No classes scheduled for this day',
            ),
            icon: Icons.schedule,
          ),
        ...cards,
        if (sessions.any((a) => sessions.any((b) => store.conflicts(a, b))))
          Panel(
            color: p.tint(3),
            child: Label(
              tr(c, 'بعضی جلسه‌ها با هم تداخل دارند', 'Some sessions overlap'),
              color: p.accent(3),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => move(shiftDay(day, -7)),
              tooltip: tr(c, 'هفته قبل', 'Previous week'),
              icon: const FigcraftIcon(
                CampusGlyph.chevronLeft,
                mirrorInRtl: true,
              ),
            ),
            Flexible(child: Label(dateText(c, day), size: 11, color: p.muted)),
            IconButton(
              onPressed: () => move(shiftDay(day, 7)),
              tooltip: tr(c, 'هفته بعد', 'Next week'),
              icon: const FigcraftIcon(
                CampusGlyph.chevronRight,
                mirrorInRtl: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
