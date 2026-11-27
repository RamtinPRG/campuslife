import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import '../features/calendar/calendar_page.dart';
import '../features/courses/course_list.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/editor/entry_form.dart';
import '../features/editor/entry_kind_picker.dart';
import '../features/events/events_page.dart';
import '../features/profile/profile_page.dart';
import '../features/reminders/notifications_page.dart';
import '../features/search/search_page.dart';
import '../features/semesters/semester_page.dart';
import '../features/timetable/timetable_page.dart';
import '../shared/entry_text.dart';
import '../shared/localization.dart';
import '../shared/navigation.dart';
import '../shared/theme.dart';
import '../shared/widgets/page_layout.dart';
import '../shared/widgets/panels.dart';
import '../shared/widgets/figcraft_icon.dart';

class CampusShell extends ConsumerStatefulWidget {
  const CampusShell({super.key});
  @override
  ConsumerState<CampusShell> createState() => _CampusShellState();
}

class _CampusShellState extends ConsumerState<CampusShell> {
  int tab = 0;
  DateTime timetableDate = DateTime.now();
  DateTime calendarDate = DateTime.now();
  void selectTab(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => tab = index);
  }

  Future<void> add(BuildContext c, CampusStore store) async {
    final kinds = switch (tab) {
      0 => [
        Kind.course,
        Kind.session,
        Kind.assignment,
        Kind.project,
        Kind.exam,
        Kind.quiz,
        Kind.event,
      ],
      1 => [Kind.session],
      2 => [Kind.course],
      _ => [Kind.event, Kind.assignment, Kind.exam, Kind.quiz],
    };
    final available = kinds
        .where(
          (k) => switch (k) {
            Kind.event => true,
            Kind.course => store.active != null,
            _ => store.courses.isNotEmpty,
          },
        )
        .toList();
    if (available.isEmpty) {
      if (store.active == null) {
        openAppPage(c, const SemestersPage());
      } else {
        await editEntry(c, Kind.course);
      }
      return;
    }
    final kind = available.length == 1
        ? available.single
        : await chooseKind(c, available);
    if (kind != null && c.mounted) {
      await editEntry(
        c,
        kind,
        initialDate: tab == 1
            ? timetableDate
            : tab == 3
            ? calendarDate
            : null,
      );
    }
  }

  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final p = Palette(c);
    final navLabels = [
      tr(c, 'خانه', 'Home'),
      tr(c, 'برنامه', 'Schedule'),
      tr(c, 'دروس', 'Courses'),
      tr(c, 'تقویم', 'Calendar'),
      tr(c, 'پروفایل', 'Profile'),
    ];
    final title = [
      '${tr(c, 'سلام،', 'Hello,')} ${store.setting<String>(store.fa ? 'name' : 'nameEn')}',
      tr(c, 'برنامه هفتگی', 'Weekly timetable'),
      tr(c, 'دروس تحصیلی', 'Courses'),
      tr(c, 'تقویم دانشگاهی', 'Academic calendar'),
      tr(c, 'پروفایل دانشجو', 'Student profile'),
    ][tab];
    final count = store.courses.length;
    final credits = store.courses.fold(
      0,
      (sum, e) => sum + e.number('credits'),
    );
    final courseCount =
        '${digits(c, count)} ${tr(c, 'درس', 'courses')} • ${units(c, credits)}';
    final term =
        store.active?.localized(store.fa) ??
        tr(c, 'نیم‌سال فعالی وجود ندارد', 'No active semester');
    final subtitle = [
      joined([dateText(c, DateTime.now(), year: true, dayName: true), term]),
      term,
      courseCount,
      monthText(c, calendarDate),
      tr(c, 'اطلاعات و تنظیمات', 'Information and settings'),
    ][tab];
    const icons = [
      CampusGlyph.home,
      CampusGlyph.timetable,
      CampusGlyph.courses,
      CampusGlyph.calendar,
      CampusGlyph.profile,
    ];
    return Scaffold(
      appBar: Heading(
        title,
        subtitle: subtitle,
        actions: [
          if (tab == 0) ...[
            IconAction(
              icon: const FigcraftIcon(CampusGlyph.search, size: 19),
              label: tr(c, 'جستجوی سراسری', 'Global search'),
              onTap: () => openAppPage(c, const SearchPage()),
            ),
            IconAction(
              icon: const FigcraftIcon(CampusGlyph.bell, size: 19),
              label: tr(c, 'یادآورها و اعلان‌ها', 'Notifications'),
              onTap: () => openAppPage(c, const NotificationsPage()),
            ),
          ],
          if (tab == 3)
            IconAction(
              icon: const FigcraftIcon(CampusGlyph.events, size: 19),
              label: tr(c, 'رویدادها', 'Events'),
              onTap: () => openAppPage(c, const EventsPage()),
            ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          Dashboard(
            onSchedule: () => selectTab(1),
            onCourses: () => selectTab(2),
          ),
          Timetable(
            onSelected: (d) {
              if (tab == 1) setState(() => timetableDate = d);
            },
          ),
          const CourseList(),
          CalendarPage(
            onSelected: (d) {
              if (tab == 3) setState(() => calendarDate = d);
            },
          ),
          const ProfilePage(),
        ],
      ),
      floatingActionButton: tab == 4
          ? null
          : FloatingActionButton(
              tooltip: tr(c, 'افزودن', 'Add'),
              onPressed: () => add(c, store),
              backgroundColor: p.blue,
              foregroundColor: Theme.of(c).colorScheme.onPrimary,
              child: const FigcraftIcon(CampusGlyph.add),
            ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: p.surface,
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SizedBox(
                height: 70,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 6,
                  ),
                  child: Row(
                    children: List.generate(
                      5,
                      (i) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Material(
                            color: tab == i ? p.blueBg : p.surface,
                            borderRadius: BorderRadius.circular(11),
                            child: Semantics(
                              selected: tab == i,
                              button: true,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () => selectTab(i),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    FigcraftIcon(
                                      icons[i],
                                      size: 21,
                                      color: tab == i ? p.blue : p.muted,
                                    ),
                                    const SizedBox(height: 3),
                                    Label(
                                      navLabels[i],
                                      size: 10,
                                      bold: tab == i,
                                      color: tab == i ? p.blue : p.muted,
                                      lines: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
