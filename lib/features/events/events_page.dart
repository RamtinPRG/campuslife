import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/widgets/page_layout.dart';
import '../academics/activity_tiles.dart';
import '../editor/entry_form.dart';
import '../../shared/widgets/figcraft_icon.dart';

class EventsPage extends ConsumerWidget {
  const EventsPage({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final store = ref.watch(campusProvider);
    final items = store.activities.where((e) => e.kind == Kind.event);
    return Scaffold(
      appBar: Heading(tr(c, 'رویدادها', 'Events'), back: true),
      body: PageList(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: [
          if (items.isEmpty)
            EmptyCard(tr(c, 'رویدادی ثبت نشده است', 'No events yet')),
          for (final item in items) ...[
            ActivityTile(store, item),
            const SizedBox(height: 12),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: tr(c, 'افزودن رویداد', 'Add event'),
        onPressed: () => editEntry(c, Kind.event),
        child: const FigcraftIcon(CampusGlyph.add),
      ),
    );
  }
}
