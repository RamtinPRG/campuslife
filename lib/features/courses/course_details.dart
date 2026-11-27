import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_text.dart';
import '../../shared/localization.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../academics/activity_tiles.dart';
import '../academics/record_actions.dart';
import '../assignments/progress_card.dart';
import '../editor/entry_form.dart';
import '../editor/entry_kind_picker.dart';
import '../../shared/widgets/figcraft_icon.dart';

class CoursePage extends ConsumerStatefulWidget {
  const CoursePage(this.id, {super.key, this.tab = 1, this.archived = false});
  final String id;
  final int tab;
  final bool archived;
  @override
  ConsumerState<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends ConsumerState<CoursePage> {
  late int tab = widget.tab;
  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final course = store.find(widget.id);
    if (course == null) {
      return Scaffold(appBar: Heading(tr(c, 'درس', 'Course'), back: true));
    }
    final readOnly = widget.archived || !store.isActive(course);
    final items = store
        .children(course.id)
        .where(
          (e) => switch (tab) {
            0 => e.kind == Kind.session,
            1 => e.kind == Kind.assignment,
            2 => e.kind == Kind.project,
            _ => e.kind == Kind.exam || e.kind == Kind.quiz,
          },
        )
        .toList();
    final sectionLabels = [
      tr(c, 'نمای کلی', 'Overview'),
      tr(c, 'تمرین‌ها', 'Assignments'),
      tr(c, 'پروژه‌ها', 'Projects'),
      tr(c, 'آزمون‌ها', 'Exams'),
    ];
    final newKind = [
      Kind.session,
      Kind.assignment,
      Kind.project,
      Kind.exam,
    ][tab];
    return Scaffold(
      appBar: Heading(
        course.localized(store.fa),
        back: true,
        subtitle: joined([
          if (course.value('code').isNotEmpty)
            '${tr(c, 'کد درس', 'Code')} ${course.value('code')}',
          localizedValue(c, course, 'instructor'),
        ]),
        actions: [if (!readOnly) recordMenu(c, store, course, pop: true)],
      ),
      body: PageList(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 95),
        children: [
          ChoiceRow(
            sectionLabels,
            tab,
            (value) => setState(() => tab = value),
            fill: true,
          ),
          const SizedBox(height: 12),
          if (tab == 0) ...[
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Label(course.localized(store.fa), bold: true, size: 16),
                  Label(
                    joined([
                      localizedValue(c, course, 'instructor'),
                      units(c, course.number('credits')),
                    ]),
                    color: Palette(c).muted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (items.isEmpty)
            EmptyCard(
              tr(c, 'هنوز موردی ثبت نشده است', 'Nothing has been added yet'),
            ),
          for (final item in items) ...[
            if (item.kind == Kind.assignment)
              ProgressCard(item, store, readOnly: readOnly, inline: true)
            else if (item.kind == Kind.session)
              SessionTile(store, item, weeklyLabel: true)
            else
              ActivityTile(store, item),
            const SizedBox(height: 12),
          ],
        ],
      ),
      floatingActionButton: readOnly
          ? null
          : FloatingActionButton(
              tooltip: tr(c, 'افزودن', 'Add'),
              onPressed: () async {
                var kind = newKind;
                if (tab == 3) {
                  final selection = await chooseKind(c, [Kind.exam, Kind.quiz]);
                  if (selection == null || !c.mounted) return;
                  kind = selection;
                }
                await editEntry(c, kind, parent: course.id);
              },
              child: const FigcraftIcon(CampusGlyph.add),
            ),
    );
  }
}
