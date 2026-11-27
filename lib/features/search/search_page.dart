import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import '../academics/activity_tiles.dart';
import '../courses/course_tile.dart';
import '../../shared/widgets/figcraft_icon.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.initial = 0});
  final int initial;
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late int filter = widget.initial;
  String query = '';
  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final list = store.entries.where((e) {
      if (!store.isActive(e)) return false;
      if (!(switch (filter) {
        1 => e.kind == Kind.assignment,
        2 => e.kind == Kind.course,
        3 => e.kind == Kind.project || e.kind == Kind.phase,
        4 => e.kind == Kind.exam || e.kind == Kind.quiz,
        _ => e.kind != Kind.semester,
      })) {
        return false;
      }
      final linked = store.courseOf(e);
      return '${e.title} ${e.english} ${e.value('description')} ${e.value('topic')} ${e.value('topicEn')} ${linked?.title ?? ''} ${linked?.english ?? ''}'
          .toLowerCase()
          .contains(query.trim().toLowerCase());
    }).toList();
    return Scaffold(
      appBar: Heading(
        tr(c, 'جستجوی سراسری', 'Global search'),
        subtitle: tr(
          c,
          'دروس، تمرین‌ها و آزمون‌ها',
          'Courses, assignments and exams',
        ),
        back: true,
      ),
      body: PageList(
        children: [
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: tr(c, 'جستجو…', 'Search…'),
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
              tr(c, 'تمرین‌ها', 'Assignments'),
              tr(c, 'دروس', 'Courses'),
              tr(c, 'پروژه‌ها', 'Projects'),
              tr(c, 'آزمون‌ها', 'Exams'),
            ],
            filter,
            (i) => setState(() => filter = i),
            strong: true,
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            EmptyCard(
              tr(c, 'نتیجه‌ای پیدا نشد', 'No results'),
              icon: Icons.search,
            ),
          for (final item in list) ...[
            if (item.kind == Kind.course)
              CourseTile(store, item)
            else if (item.kind == Kind.session)
              SessionTile(store, item, weeklyLabel: true)
            else
              ActivityTile(store, item),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
