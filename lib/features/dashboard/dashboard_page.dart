import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_labels.dart';
import '../../shared/entry_text.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../academics/activity_tiles.dart';
import '../academics/record_routes.dart';
import '../assignments/progress_card.dart';
import '../editor/entry_kind_picker.dart';
import '../search/search_page.dart';
import '../../shared/widgets/figcraft_icon.dart';

class Dashboard extends ConsumerWidget {
  const Dashboard({
    super.key,
    required this.onSchedule,
    required this.onCourses,
  });
  final VoidCallback onSchedule;
  final VoidCallback onCourses;
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final store = ref.watch(campusProvider);
    final p = Palette(c);
    final now = DateTime.now();
    final activities = store.activities;
    final assignments = activities
        .where((e) => e.kind == Kind.assignment && !e.complete)
        .toList();
    final sessions = store.sessionsOn(now);
    final weeksAhead = activities
        .where(
          (e) =>
              [Kind.exam, Kind.quiz, Kind.event].contains(e.kind) &&
              e.due != null &&
              !e.due!.isBefore(dayOnly(now)),
        )
        .take(2);
    final todayActivities = activities.where(
      (e) => e.due != null && sameDay(e.due!, now) && !e.complete,
    );
    final credits = store.courses.fold(
      0,
      (sum, e) => sum + e.number('credits'),
    );
    final figures = [
      (
        tr(c, 'تمرین‌های فعال', 'Active tasks'),
        (digits(c, assignments.length)),
        2,
      ),
      (tr(c, 'واحدهای جاری', 'Current credits'), units(c, credits), 1),
      (
        tr(c, 'معدل کل', 'Overall GPA'),
        digits(
          c,
          store.setting<String>('gpa').isEmpty
              ? '—'
              : store.setting<String>('gpa'),
        ),
        0,
      ),
    ];
    return PageList(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 85),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < figures.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Panel(
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    height: 60,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Label(
                          figures[i].$1,
                          size: 10,
                          color: p.muted,
                          lines: 1,
                        ),
                        const SizedBox(height: 4),
                        Label(
                          figures[i].$2,
                          size: 15,
                          bold: true,
                          color: p.accent(figures[i].$3),
                          lines: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Section(
          tr(c, 'کلاس‌های امروز', 'Today’s classes'),
          action: tr(c, 'مشاهده برنامه', 'View schedule'),
          onTap: onSchedule,
        ),
        if (sessions.isEmpty)
          EmptyCard(
            tr(c, 'امروز کلاسی ثبت نشده است', 'No classes scheduled today'),
            icon: Icons.schedule,
          )
        else
          SessionTile(store, sessions.first, range: false, height: 84),
        if (sessions.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Label(
                tr(
                  c,
                  '${digits(c, sessions.length - 1)} کلاس دیگر در برنامه امروز',
                  '${sessions.length - 1} more in today’s schedule',
                ),
                size: 10,
                color: p.muted,
              ),
            ),
          ),
        Section(
          tr(c, 'مهلت‌ها و تکالیف', 'Deadlines & assignments'),
          action: tr(c, 'همه تکالیف', 'All assignments'),
          onTap: () => openAppPage(c, const SearchPage(initial: 1)),
        ),
        if (assignments.isEmpty)
          EmptyCard(
            tr(c, 'تکلیف بازی وجود ندارد', 'No open assignments'),
            icon: Icons.checklist,
          )
        else ...[
          ProgressCard(
            assignments.firstWhere(
              (e) => e.extensions.isNotEmpty && e.status(now) == 'extended',
              orElse: () => assignments.first,
            ),
            store,
          ),
          if (todayActivities.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Label(
                joined(
                  todayActivities.map(
                    (e) =>
                        '${e.localized(store.fa)} · ${dateText(c, e.due, time: true)}',
                  ),
                ),
                size: 10,
                color: p.muted,
                lines: 2,
              ),
            ),
        ],
        for (final item in weeksAhead) ...[
          const SizedBox(height: 12),
          Panel(
            color: p.tint(entryAccent(item)),
            onTap: () => openRecord(c, store, item),
            child: Row(
              children: [
                CampusIcon(
                  kindIcon(item.kind),
                  color: p.accent(entryAccent(item)),
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(
                        item.localized(store.fa),
                        size: 13,
                        bold: true,
                        color: p.accent(entryAccent(item)),
                      ),
                      Label(
                        joined([
                          dateText(c, item.due),
                          localizedValue(c, item, 'place'),
                          if (item.due != null)
                            '${digits(c, dayOnly(item.due!).difference(dayOnly(now)).inDays)} ${tr(c, 'روز مانده', 'days away')}',
                        ]),
                        size: 11,
                        color: p.accent(entryAccent(item)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (store.courses.isEmpty)
          TextButton(
            onPressed: onCourses,
            child: Text(tr(c, 'نمایش دروس', 'View courses')),
          ),
      ],
    );
  }
}
