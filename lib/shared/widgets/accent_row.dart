import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'panels.dart';

class AccentRow extends StatelessWidget {
  const AccentRow({
    super.key,
    required this.title,
    this.subtitle,
    this.detail,
    this.tag,
    this.accent = 0,
    this.onTap,
    this.onLongPress,
    this.height = 80,
  });
  final String title;
  final String? subtitle;
  final String? detail;
  final Widget? tag;
  final int accent;
  final double height;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    return Panel(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height - 16),
        child: Row(
          children: [
            Container(
              width: 5,
              height: height - 24,
              decoration: BoxDecoration(
                color: p.accent(accent),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Label(title, size: 13, bold: true),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Label(subtitle!, size: 11, color: p.muted),
                  if (detail != null && detail!.isNotEmpty)
                    Label(detail!, size: 10, color: p.accent(accent)),
                ],
              ),
            ),
            if (tag != null) ...[const SizedBox(width: 7), tag!],
          ],
        ),
      ),
    );
  }
}
