import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../courses/course_details.dart';
import 'record_details.dart';

void openCourse(
  BuildContext c,
  Entry course, {
  int tab = 1,
  bool archived = false,
}) => Navigator.of(c).push(
  MaterialPageRoute<void>(
    builder: (_) => CoursePage(course.id, tab: tab, archived: archived),
  ),
);

void openRecord(BuildContext c, CampusStore store, Entry e) {
  if (e.kind == Kind.course) {
    openCourse(c, e);
  } else {
    Navigator.of(c).push(
      MaterialPageRoute<void>(
        builder: (_) => RecordPage(e.id, readOnly: !store.isActive(e)),
      ),
    );
  }
}
