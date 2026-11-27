import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_labels.dart';
import '../../shared/entry_text.dart';
import '../../shared/image_bytes.dart';
import '../../shared/localization.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../assignments/progress_card.dart';
import '../editor/entry_form.dart';
import '../editor/field_options.dart';
import 'activity_tiles.dart';
import 'record_actions.dart';
import 'record_routes.dart';

class RecordPage extends ConsumerWidget {
  const RecordPage(this.id, {super.key, this.readOnly = false});
  final String id;
  final bool readOnly;
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final store = ref.watch(campusProvider);
    final item = store.find(id);
    if (item == null) {
      return Scaffold(appBar: Heading(tr(c, 'جزئیات', 'Details'), back: true));
    }
    final p = Palette(c);
    final course = store.courseOf(item);
    final photo = imageBytes(item.value('photo'));
    final phases = item.kind == Kind.project
        ? store.children(item.id, Kind.phase)
        : const <Entry>[];
    final phaseProgress = phases.isEmpty
        ? 0.0
        : phases.fold<double>(0, (acc, e) => acc + e.progress) / phases.length;
    return Scaffold(
      appBar: Heading(
        item.localized(store.fa),
        back: true,
        subtitle: joined([
          kindName(c, item.kind),
          if (course != null) course.localized(store.fa),
        ]),
        actions: [if (!readOnly) recordMenu(c, store, item, pop: true)],
      ),
      body: PageList(
        children: [
          if (item.kind == Kind.assignment || item.kind == Kind.phase)
            ProgressCard(item, store, inline: true, readOnly: readOnly)
          else if (item.kind == Kind.session) ...[
            SessionTile(store, item, weeklyLabel: true),
            if (course != null)
              TextButton(
                onPressed: () =>
                    openCourse(c, course, tab: 0, archived: readOnly),
                child: Text(tr(c, 'مشاهده درس', 'Open course')),
              ),
          ] else
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (photo != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          photo,
                          width: double.infinity,
                          height: 190,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  Label(item.localized(store.fa), size: 16, bold: true),
                  if (item.due != null)
                    Label(
                      dateText(c, item.due, year: true, time: true),
                      size: 12,
                      color: p.blue,
                      bold: true,
                    ),
                  if (item.kind == Kind.event)
                    Label(
                      category(c, item.value('category')),
                      size: 12,
                      color: p.muted,
                    ),
                  for (final field in ['place', 'topics', 'description'])
                    if (localizedValue(c, item, field).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 9),
                        child: Label(localizedValue(c, item, field)),
                      ),
                  if (item.kind == Kind.exam || item.kind == Kind.quiz) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(c, 'آماده‌ام', 'I’m prepared')),
                      value: item.flag('prepared'),
                      onChanged: readOnly
                          ? null
                          : (value) => store.put(
                              item.update(values: {'prepared': value}),
                            ),
                    ),
                  ],
                  if (item.kind == Kind.project) ...[
                    const SizedBox(height: 8),
                    Label(
                      '${tr(c, 'پیشرفت پروژه', 'Project progress')}: ${digits(c, (phaseProgress * 100).round())}٪',
                      size: 11,
                      color: p.muted,
                    ),
                    const SizedBox(height: 5),
                    LinearProgressIndicator(value: phaseProgress),
                  ],
                ],
              ),
            ),
          if (item.kind == Kind.project) ...[
            const SizedBox(height: 12),
            Section(
              tr(c, 'فازهای پروژه', 'Project phases'),
              action: readOnly ? null : tr(c, 'افزودن فاز', 'Add phase'),
              onTap: () => editEntry(c, Kind.phase, parent: item.id),
            ),
            if (phases.isEmpty)
              EmptyCard(tr(c, 'هنوز فازی ثبت نشده است', 'No phases yet')),
            for (final item in phases) ...[
              ProgressCard(item, store),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}
