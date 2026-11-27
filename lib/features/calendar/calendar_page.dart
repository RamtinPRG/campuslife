import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_labels.dart';
import '../../shared/localization.dart';
import '../../shared/widgets/accent_row.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../academics/activity_tiles.dart';
import '../academics/record_routes.dart';
import 'date_grid.dart';
import '../../shared/widgets/figcraft_icon.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key, required this.onSelected});
  final ValueChanged<DateTime> onSelected;
  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  DateTime selected = DateTime.now();
  DateTime shown = DateTime.now();
  bool weekly = false;
  Kind? type;
  String? course;
  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final sources = store.activities
        .where(
          (e) =>
              (type == null || e.kind == type) &&
              (course == null || store.courseOf(e)?.id == course),
        )
        .toList();
    final byDay = <DateTime, List<Entry>>{};
    for (final e in sources) {
      if (e.due != null) (byDay[dayOnly(e.due!)] ??= []).add(e);
    }
    List<Entry> agenda(DateTime d) {
      final rows = [
        if (type == null || type == Kind.session)
          ...store
              .sessionsOn(d)
              .where((e) => course == null || e.parent == course),
        ...?byDay[dayOnly(d)],
      ];
      int minute(Entry e) => e.kind == Kind.session
          ? e.number('start')
          : (e.due?.hour ?? 0) * 60 + (e.due?.minute ?? 0);
      rows.sort((a, b) => minute(a).compareTo(minute(b)));
      return rows;
    }

    final items = agenda(selected);
    return PageList(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 85),
      children: [
        Panel(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 9),
          child: Column(
            children: [
              MonthControls(shown, (offset) {
                final next = weekly
                    ? shiftDay(shown, 7 * offset)
                    : monthStart(c, shown, offset);
                setState(() {
                  shown = next;
                  selected = next;
                });
                widget.onSelected(next);
              }, weekly: weekly),
              DateGrid(
                shown: shown,
                selected: selected,
                onDay: (d) {
                  setState(() => selected = d);
                  widget.onSelected(d);
                },
                weekly: weekly,
                weekStart: store.setting<int>('weekStart'),
                markers: (day) => [
                  for (final item in agenda(day))
                    item.kind == Kind.session
                        ? store.courseOf(item)?.number('color') ?? 0
                        : entryAccent(item),
                ],
              ),
              const SizedBox(height: 7),
              ChoiceRow(
                [tr(c, 'ماهانه', 'Month'), tr(c, 'هفتگی', 'Week')],
                weekly ? 1 : 0,
                (i) => setState(() {
                  weekly = i == 1;
                  shown = selected;
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: Label(
                '${tr(c, 'رویدادهای', 'Agenda for')} ${dateText(c, selected, dayName: true)}',
                bold: true,
              ),
            ),
            IconAction(
              icon: const FigcraftIcon(CampusGlyph.filter, size: 19),
              label: tr(c, 'فیلتر', 'Filter'),
              onTap: () => filter(c, store),
            ),
            IconAction(
              icon: const FigcraftIcon(CampusGlyph.calendar, size: 19),
              label: tr(c, 'امروز', 'Today'),
              onTap: () {
                final date = DateTime.now();
                setState(() {
                  shown = date;
                  selected = date;
                });
                widget.onSelected(date);
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (type != null || course != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(
              spacing: 5,
              children: [
                if (type != null) Tag(kindName(c, type!)),
                if (course != null)
                  Tag(
                    store.find(course)?.localized(store.fa) ?? '—',
                    accent: 1,
                  ),
              ],
            ),
          ),
        if (items.isEmpty)
          EmptyCard(
            tr(c, 'این روز برنامه‌ای ندارد', 'Nothing scheduled on this day'),
            icon: Icons.event_available_outlined,
          ),
        for (final item in items) ...[
          if (item.kind == Kind.session)
            SessionTile(store, item, height: 56, range: false)
          else
            AccentRow(
              title: item.localized(store.fa),
              height: 56,
              accent: entryAccent(item),
              onTap: () => openRecord(c, store, item),
              tag: Tag(
                clock(c, item.due!.hour * 60 + item.due!.minute),
                accent: entryAccent(item),
              ),
            ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Future<void> filter(BuildContext c, CampusStore store) async {
    final result = await showModalBottomSheet<({Kind? kind, String? course})>(
      context: c,
      useSafeArea: true,
      builder: (c) {
        Kind? selectedType = type;
        String? selectedCourse = course;
        return StatefulBuilder(
          builder: (c, update) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Label(
                  tr(c, 'فیلتر تقویم', 'Calendar filters'),
                  size: 16,
                  bold: true,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<Kind?>(
                  initialValue: selectedType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: tr(c, 'نوع فعالیت', 'Activity type'),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(tr(c, 'همه', 'All')),
                    ),
                    for (final item in [
                      Kind.session,
                      Kind.assignment,
                      Kind.phase,
                      Kind.exam,
                      Kind.quiz,
                      Kind.event,
                    ])
                      DropdownMenuItem(
                        value: item,
                        child: Text(kindName(c, item)),
                      ),
                  ],
                  onChanged: (v) => update(() => selectedType = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: store.courses.any((e) => e.id == selectedCourse)
                      ? selectedCourse
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: tr(c, 'درس', 'Course'),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(tr(c, 'همه', 'All')),
                    ),
                    for (final e in store.courses)
                      DropdownMenuItem(
                        value: e.id,
                        child: Text(e.localized(store.fa)),
                      ),
                  ],
                  onChanged: (v) => update(() => selectedCourse = v),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.pop(c, (
                    kind: selectedType,
                    course: selectedCourse,
                  )),
                  child: Text(tr(c, 'اعمال فیلتر', 'Apply filters')),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (result != null && mounted) {
      setState(() {
        type = result.kind;
        course = result.course;
      });
    }
  }
}
