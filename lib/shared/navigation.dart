import 'package:material_ui/material_ui.dart';

import 'localization.dart';
import 'theme.dart';
import 'widgets/panels.dart';
import 'widgets/figcraft_icon.dart';

Future<bool> confirm(
  BuildContext c,
  String title,
  String message,
  String label,
) async =>
    await showDialog<bool>(
      context: c,
      builder: (context) => AlertDialog(
        icon: FigcraftIcon(CampusGlyph.warning, color: Palette(context).red),
        title: Label(title, size: 17, bold: true),
        content: Label(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'انصراف', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(label),
          ),
        ],
      ),
    ) ??
    false;

void notice(BuildContext c, String message) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(message)));

void openAppPage(BuildContext c, Widget page) =>
    Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => page));
