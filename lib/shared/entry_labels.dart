import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'localization.dart';

String kindName(BuildContext c, Kind kind) => switch (kind) {
  Kind.semester => tr(c, 'نیم‌سال', 'Semester'),
  Kind.course => tr(c, 'درس', 'Course'),
  Kind.session => tr(c, 'جلسه کلاس', 'Class session'),
  Kind.assignment => tr(c, 'تمرین', 'Assignment'),
  Kind.project => tr(c, 'پروژه', 'Project'),
  Kind.phase => tr(c, 'فاز پروژه', 'Project phase'),
  Kind.exam => tr(c, 'امتحان', 'Exam'),
  Kind.quiz => tr(c, 'کوییز', 'Quiz'),
  Kind.event => tr(c, 'رویداد', 'Event'),
};

int entryAccent(Entry item) => switch (item.kind) {
  Kind.exam || Kind.quiz => 2,
  Kind.phase || Kind.project => 1,
  Kind.event => 3,
  Kind.course => item.number('color'),
  _ => 0,
};

String statusName(BuildContext c, String status) => switch (status) {
  'completed' => tr(c, 'تکمیل‌شده', 'Completed'),
  'overdue' => tr(c, 'مهلت گذشته', 'Overdue'),
  'extended' => tr(c, 'تمدید شده', 'Extended'),
  'inProgress' => tr(c, 'در حال انجام', 'In progress'),
  _ => tr(c, 'شروع‌نشده', 'Not started'),
};

int statusAccent(String status) => switch (status) {
  'completed' => 5,
  'overdue' => 4,
  'extended' => 3,
  'inProgress' => 0,
  _ => -1,
};
