import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../editor/entry_form.dart';

Future<void> deleteRecord(
  BuildContext c,
  CampusStore store,
  Entry row, {
  bool pop = false,
}) async {
  final ok = await confirm(
    c,
    tr(c, 'حذف شود؟', 'Delete this item?'),
    row.kind == Kind.course || row.kind == Kind.project
        ? tr(
            c,
            'موارد وابسته هم حذف می‌شوند.',
            'Linked items will also be deleted.',
          )
        : row.localized(store.fa),
    tr(c, 'حذف', 'Delete'),
  );
  if (!ok || !c.mounted) return;
  try {
    await store.remove(row);
    if (pop && c.mounted) Navigator.pop(c);
  } catch (_) {
    if (c.mounted) {
      notice(c, tr(c, 'حذف انجام نشد', 'Could not delete the item'));
    }
  }
}

PopupMenuButton<String> recordMenu(
  BuildContext c,
  CampusStore store,
  Entry row, {
  bool pop = false,
}) => PopupMenuButton<String>(
  tooltip: tr(c, 'عملیات', 'Actions'),
  icon: const Icon(Icons.more_vert),
  onSelected: (value) {
    if (value == 'edit') {
      editEntry(c, row.kind, entry: row);
    } else {
      deleteRecord(c, store, row, pop: pop);
    }
  },
  itemBuilder: (c) => [
    PopupMenuItem(value: 'edit', child: Text(tr(c, 'ویرایش', 'Edit'))),
    PopupMenuItem(value: 'delete', child: Text(tr(c, 'حذف', 'Delete'))),
  ],
);
