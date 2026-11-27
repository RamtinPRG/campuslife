import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import 'course_tile.dart';
import '../../shared/widgets/figcraft_icon.dart';

class CourseList extends ConsumerStatefulWidget {
  const CourseList({super.key});
  @override
  ConsumerState<CourseList> createState() => _CourseListState();
}

class _CourseListState extends ConsumerState<CourseList> {
  String query = '';
  int filter = 0;
  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final courses = store.courses.where((row) {
      final text =
          '${row.title} ${row.english} ${row.value('instructor')} ${row.value('instructorEn')} ${row.value('code')}'
              .toLowerCase();
      if (!text.contains(query.trim().toLowerCase())) return false;
      return switch (filter) {
        1 =>
          store
              .children(row.id, Kind.session)
              .any((e) => [0, 2].contains(e.number('day'))),
        2 => store.children(row.id, Kind.project).isNotEmpty,
        _ => true,
      };
    }).toList();
    return PageList(
      children: [
        TextField(
          onChanged: (value) => setState(() => query = value),
          decoration: InputDecoration(
            hintText: tr(c, 'جستجوی درس...', 'Search courses…'),
            prefixIcon: const Center(
              widthFactor: 1,
              child: FigcraftIcon(CampusGlyph.search, size: 20),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ChoiceRow(
          [
            tr(c, 'همه', 'All'),
            tr(c, 'شنبه/دوشنبه', 'Sat / Mon'),
            tr(c, 'دارای پروژه', 'With projects'),
          ],
          filter,
          (value) => setState(() => filter = value),
        ),
        const SizedBox(height: 12),
        if (courses.isEmpty)
          EmptyCard(
            tr(c, 'درسی برای نمایش وجود ندارد', 'No courses to display'),
            icon: Icons.menu_book_outlined,
          ),
        for (final course in courses) ...[
          CourseTile(store, course),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
