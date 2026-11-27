import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../shared/entry_labels.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/figcraft_icon.dart';

Future<Kind?> chooseKind(BuildContext c, List<Kind> kinds) =>
    showModalBottomSheet<Kind>(
      context: c,
      useSafeArea: true,
      builder: (c) => ListView(
        shrinkWrap: true,
        children: [
          for (final kind in kinds)
            ListTile(
              leading: CampusIcon(kindIcon(kind), color: Palette(c).blue),
              title: Text(kindName(c, kind)),
              onTap: () => Navigator.pop(c, kind),
            ),
        ],
      ),
    );

IconData kindIcon(Kind kind) => switch (kind) {
  Kind.course => Icons.menu_book_outlined,
  Kind.session => Icons.schedule,
  Kind.assignment => Icons.assignment_outlined,
  Kind.project || Kind.phase => Icons.folder_outlined,
  Kind.exam || Kind.quiz => Icons.school_outlined,
  Kind.semester => Icons.layers_outlined,
  Kind.event => Icons.event_outlined,
};
