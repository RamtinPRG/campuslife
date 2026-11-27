import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_labels.dart';
import '../../shared/entry_text.dart';
import '../../shared/localization.dart';
import '../../shared/widgets/accent_row.dart';
import '../../shared/widgets/panels.dart';
import '../editor/field_options.dart';
import 'record_routes.dart';

class ActivityTile extends StatelessWidget {
  const ActivityTile(this.store, this.item, {super.key, this.height = 68});
  final CampusStore store;
  final Entry item;
  final double height;
  @override
  Widget build(BuildContext c) {
    final course = store.courseOf(item);
    return AccentRow(
      title: item.localized(store.fa),
      accent: entryAccent(item),
      height: height,
      onTap: () => openRecord(c, store, item),
      subtitle: joined([
        if (course != null) course.localized(store.fa),
        localizedValue(c, item, 'place'),
        if (item.kind == Kind.project)
          '${digits(c, store.children(item.id, Kind.phase).length)} ${tr(c, 'فاز', 'phases')}'
        else if (item.kind == Kind.event)
          category(c, item.value('category')),
      ]),
      tag: item.due == null
          ? null
          : Tag(dateText(c, item.due), accent: entryAccent(item)),
    );
  }
}

class SessionTile extends StatelessWidget {
  const SessionTile(
    this.store,
    this.item, {
    super.key,
    this.range = true,
    this.weeklyLabel = false,
    this.height = 80,
  });
  final CampusStore store;
  final Entry item;
  final bool range;
  final bool weeklyLabel;
  final double height;
  @override
  Widget build(BuildContext c) {
    final course = store.courseOf(item);
    final color = item.number('color', course?.number('color') ?? 0);
    final a = clock(c, item.number('start'));
    final b = clock(c, item.number('end'));
    final room = localizedValue(c, item, 'place');
    return AccentRow(
      title: course?.localized(store.fa) ?? item.localized(store.fa),
      subtitle: joined([
        if (weeklyLabel)
          item.flag('repeat')
              ? weekDay(c, item.number('day'))
              : dateText(c, item.date('date')),
        if (room.isNotEmpty) '${tr(c, 'کلاس', 'Room')} ${digits(c, room)}',
        localizedValue(
          c,
          item,
          'instructor',
          course == null ? '' : localizedValue(c, course, 'instructor'),
        ),
      ]),
      detail: localizedValue(c, item, 'topic').isEmpty
          ? null
          : '${tr(c, 'مبحث', 'Topic')}: ${localizedValue(c, item, 'topic')}',
      height: height,
      accent: color,
      onTap: () => openRecord(c, store, item),
      tag: Tag(range ? '\u200e$a – $b\u200e' : a, accent: color),
    );
  }
}
