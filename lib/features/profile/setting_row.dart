import 'package:material_ui/material_ui.dart';

import '../../shared/theme.dart';
import '../../shared/widgets/panels.dart';
import '../../shared/widgets/figcraft_icon.dart';

class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: [
            CampusIcon(icon, size: 19, color: p.blue),
            const SizedBox(width: 8),
            Expanded(child: Label(title, bold: true, size: 12)),
            if (value != null)
              Flexible(
                child: Label(value!, size: 11, color: p.muted, lines: 1),
              ),
            if (onTap != null)
              FigcraftIcon(
                CampusGlyph.chevronRight,
                mirrorInRtl: true,
                size: 17,
                color: p.muted,
              ),
          ],
        ),
      ),
    );
  }
}
