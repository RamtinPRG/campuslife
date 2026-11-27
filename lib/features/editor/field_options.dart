import 'package:material_ui/material_ui.dart';

import '../../shared/localization.dart';

const categories = ['personal', 'workshop', 'seminar', 'culture', 'sport'];
String category(BuildContext c, String value) => switch (value) {
  'workshop' => tr(c, 'کارگاه', 'Workshop'),
  'seminar' => tr(c, 'سمینار', 'Seminar'),
  'culture' => tr(c, 'فرهنگی', 'Cultural'),
  'sport' => tr(c, 'ورزشی', 'Sports'),
  _ => tr(c, 'شخصی', 'Personal'),
};
const reminderValues = [-2, -1, 0, 15, 30, 60, 120, 1440];
String reminderName(BuildContext c, int item) => switch (item) {
  -2 => tr(c, 'پیش‌فرض برنامه', 'App default'),
  -1 => tr(c, 'خاموش', 'Off'),
  0 => tr(c, 'در زمان رویداد', 'At the event time'),
  1440 => tr(c, 'یک روز قبل', '1 day before'),
  _ => tr(c, '${digits(c, item)} دقیقه قبل', '$item minutes before'),
};
