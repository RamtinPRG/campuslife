import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/store.dart';
import 'localization.dart';

String joined(Iterable<String> pieces) =>
    pieces.where((s) => s.isNotEmpty).join(' • ');
String localizedValue(
  BuildContext c,
  Entry e,
  String key, [
  String fallback = '',
]) => isFa(c)
    ? e.value(key, fallback)
    : e.value('${key}En', e.value(key, fallback));
String units(BuildContext c, int n) =>
    '${digits(c, n)} ${tr(c, 'واحد', 'credits')}';
String courseCaption(
  BuildContext c,
  CampusStore store,
  Entry course,
) => joined([
  localizedValue(c, course, 'instructor'),
  if (store.children(course.id, Kind.session).isNotEmpty)
    '${store.children(course.id, Kind.session).map((e) => weekDay(c, e.number('day'))).toSet().join(tr(c, ' و ', ' / '))} ${clock(c, store.children(course.id, Kind.session).first.number('start'))}',
]);
