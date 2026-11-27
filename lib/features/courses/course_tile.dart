import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_text.dart';
import '../../shared/localization.dart';
import '../../shared/widgets/accent_row.dart';
import '../../shared/widgets/panels.dart';
import '../academics/record_routes.dart';

class CourseTile extends StatelessWidget {
  const CourseTile(this.store, this.course, {super.key, this.archived = false});
  final CampusStore store;
  final Entry course;
  final bool archived;
  @override
  Widget build(BuildContext c) {
    final children = store.children(course.id);
    final assigns = children.where((e) => e.kind == Kind.assignment).length;
    final projects = children.where((e) => e.kind == Kind.project).length;
    final exams = children
        .where((e) => e.kind == Kind.exam || e.kind == Kind.quiz)
        .length;
    final color = course.number('color');
    return AccentRow(
      title: course.localized(store.fa),
      subtitle: courseCaption(c, store, course),
      detail: joined([
        if (assigns > 0)
          '${digits(c, assigns)} ${tr(c, 'تمرین', 'assignments')}',
        if (projects > 0)
          '${digits(c, projects)} ${tr(c, 'پروژه', 'projects')}',
        if (exams > 0) '${digits(c, exams)} ${tr(c, 'آزمون', 'assessments')}',
      ]),
      height: 92,
      accent: color,
      tag: Tag(units(c, course.number('credits')), accent: color),
      onTap: () => openCourse(c, course, archived: archived),
    );
  }
}
