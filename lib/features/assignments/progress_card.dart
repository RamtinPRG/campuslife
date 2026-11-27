import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_labels.dart';
import '../../shared/entry_text.dart';
import '../../shared/localization.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/panels.dart';
import '../academics/record_actions.dart';
import '../academics/record_routes.dart';
import 'deadline_extension.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard(
    this.item,
    this.store, {
    super.key,
    this.inline = false,
    this.readOnly = false,
  });
  final Entry item;
  final CampusStore store;
  final bool inline;
  final bool readOnly;

  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    final status = item.status(DateTime.now());
    final course = store.courseOf(item);
    final due = item.due;
    final progress =
        '${digits(c, item.checked)} ${tr(c, 'از', 'of')} ${digits(c, item.checklist.length)}';
    final statusText = status == 'extended'
        ? '${tr(c, 'تمدید تا', 'Extended to')} ${dateText(c, due)}'
        : statusName(c, status);
    return Panel(
      onTap: inline ? null : () => openRecord(c, store, item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Label(item.localized(store.fa), bold: true, size: 13),
              ),
              Tag(statusText, accent: statusAccent(status)),
              if (inline && !readOnly)
                SizedBox(width: 34, child: recordMenu(c, store, item)),
            ],
          ),
          const SizedBox(height: 7),
          Label(
            inline
                ? '${tr(c, 'مهلت رسمی', 'Original deadline')}: ${dateText(c, item.date('date'), time: true)}'
                : joined([
                    course?.localized(store.fa) ?? '',
                    if (item.checklist.isNotEmpty)
                      '${tr(c, 'پیشرفت', 'Progress')}: $progress'
                    else
                      dateText(c, due, time: true),
                  ]),
            size: 11,
            color: p.muted,
          ),
          if (inline && item.value('description').isNotEmpty) ...[
            const SizedBox(height: 8),
            Label(localizedValue(c, item, 'description')),
          ],
          const SizedBox(height: 8),
          if (item.checklist.isNotEmpty || !inline)
            LinearProgressIndicator(
              value: item.progress,
              minHeight: 5,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: p.line,
              color: p.blue,
            ),
          if (inline && item.checklist.isNotEmpty) ...[
            const SizedBox(height: 9),
            Label(
              '${tr(c, 'چک‌لیست', 'Checklist')} ($progress)',
              bold: true,
              size: 11,
            ),
            for (var i = 0; i < item.checklist.length; i++)
              CheckboxListTile(
                dense: true,
                visualDensity: VisualDensity.compact,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Label(
                  (store.fa
                          ? item.checklist[i]['title']
                          : item.checklist[i]['en'] ??
                                item.checklist[i]['title'])
                      as String,
                  size: 12,
                ),
                value: item.checklist[i]['done'] == true,
                onChanged: readOnly
                    ? null
                    : (done) {
                        store.update(item.id, (latest) {
                          final tasks = latest.checklist;
                          if (i >= tasks.length) return latest;
                          tasks[i]['done'] = done == true;
                          return latest.update(
                            values: {'checklist': tasks, 'done': false},
                          );
                        });
                      },
              ),
          ],
          if (inline && !readOnly)
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () {
                    store.update(item.id, (latest) {
                      final reopening = latest.complete;
                      final tasks = latest.checklist;
                      if (reopening &&
                          tasks.isNotEmpty &&
                          tasks.every((task) => task['done'] == true)) {
                        tasks.last['done'] = false;
                      }
                      return latest.update(
                        values: {'done': !reopening, 'checklist': tasks},
                      );
                    });
                  },
                  child: Text(
                    item.complete
                        ? tr(c, 'بازگشایی', 'Reopen')
                        : tr(c, 'تکمیل', 'Complete'),
                  ),
                ),
                if (due != null)
                  TextButton(
                    onPressed: () => extendDeadline(c, store, item),
                    child: Text(tr(c, 'تمدید مهلت', 'Extend deadline')),
                  ),
              ],
            ),
          if (inline && item.extensions.isNotEmpty) ...[
            const SizedBox(height: 4),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Label(
                tr(c, 'تاریخچه تمدید', 'Extension history'),
                size: 11,
                bold: true,
              ),
              children: [
                for (final ext in item.extensions)
                  ListTile(
                    dense: true,
                    title: Label(
                      dateText(
                        c,
                        DateTime.tryParse(ext['date'] as String)?.toLocal(),
                        year: true,
                        time: true,
                      ),
                      size: 11,
                    ),
                    subtitle: Label(
                      ext['reason'] as String? ?? '',
                      size: 11,
                      color: p.muted,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
