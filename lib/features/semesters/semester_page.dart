import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_text.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../courses/course_tile.dart';
import '../editor/entry_form.dart';
import '../../shared/widgets/figcraft_icon.dart';

class SemestersPage extends ConsumerWidget {
  const SemestersPage({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final store = ref.watch(campusProvider);
    final active = store.active;
    final archived = store
        .children(null, Kind.semester)
        .where((e) => e.id != active?.id);
    final p = Palette(c);
    return Scaffold(
      appBar: Heading(
        tr(c, 'مدیریت نیم‌سال‌ها', 'Semesters'),
        back: true,
        subtitle: tr(c, 'آرشیو و ترم جدید', 'Archive & start a term'),
      ),
      body: PageList(
        children: [
          if (active != null)
            Panel(
              color: p.blueBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Label(
                          active.localized(store.fa),
                          color: p.blue,
                          size: 15,
                          bold: true,
                        ),
                      ),
                      Tag(tr(c, 'ترم جاری', 'Current')),
                      IconButton(
                        tooltip: tr(c, 'ویرایش ترم', 'Edit semester'),
                        onPressed: () =>
                            editEntry(c, Kind.semester, entry: active),
                        icon: FigcraftIcon(
                          CampusGlyph.edit,
                          color: p.blue,
                          size: 17,
                        ),
                      ),
                    ],
                  ),
                  Label(
                    joined([
                      '${digits(c, store.courses.length)} ${tr(c, 'درس', 'courses')}',
                      units(
                        c,
                        store.courses.fold(
                          0,
                          (sum, e) => sum + e.number('credits'),
                        ),
                      ),
                    ]),
                    size: 11,
                    color: p.blue,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    onPressed: () => archive(c, store, startNew: true),
                    child: Text(tr(c, 'اتمام نیم‌سال', 'End semester')),
                  ),
                ],
              ),
            )
          else
            EmptyCard(
              tr(c, 'نیم‌سال فعالی وجود ندارد', 'No active semester'),
              icon: Icons.layers_outlined,
            ),
          const SizedBox(height: 10),
          Section(tr(c, 'ترم‌های پیشین', 'Previous semesters')),
          if (archived.isEmpty)
            EmptyCard(tr(c, 'ترمی در آرشیو نیست', 'No archived semesters')),
          for (final item in archived) ...[
            Panel(
              onTap: () => openAppPage(c, _ArchivePage(item)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Label(item.localized(store.fa), bold: true),
                  Label(
                    '${dateText(c, item.date('date'), year: true)} – ${dateText(c, item.date('endDate'), year: true)}',
                    size: 11,
                    color: p.muted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: active == null
                ? () => editEntry(c, Kind.semester)
                : () => archive(c, store, startNew: true),
            icon: const FigcraftIcon(CampusGlyph.add),
            label: Text(tr(c, 'ایجاد نیم‌سال جدید', 'New semester')),
          ),
        ],
      ),
    );
  }

  Future<void> archive(
    BuildContext c,
    CampusStore store, {
    required bool startNew,
  }) async {
    final ok = await confirm(
      c,
      tr(c, 'اتمام نیم‌سال جاری؟', 'End the current semester?'),
      tr(
        c,
        'دروس و فعالیت‌های این ترم در آرشیو همین نیم‌سال باقی می‌مانند.',
        'Courses and unfinished activities will remain in this semester’s archive.',
      ),
      tr(c, 'آرشیو و شروع', 'Archive and start'),
    );
    if (ok && c.mounted && startNew) await editEntry(c, Kind.semester);
  }
}

class _ArchivePage extends ConsumerWidget {
  const _ArchivePage(this.term);
  final Entry term;
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final store = ref.watch(campusProvider);
    final list = store.children(term.id, Kind.course);
    return Scaffold(
      appBar: Heading(
        term.localized(store.fa),
        back: true,
        subtitle: tr(c, 'آرشیو نیم‌سال', 'Semester archive'),
      ),
      body: PageList(
        children: [
          if (list.isEmpty)
            EmptyCard(
              tr(
                c,
                'درسی در این نیم‌سال ثبت نشده است',
                'There are no courses in this semester',
              ),
            ),
          for (final item in list) ...[
            CourseTile(store, item, archived: true),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
