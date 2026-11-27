import 'package:material_ui/material_ui.dart';

import '../localization.dart';
import '../theme.dart';
import 'figcraft_icon.dart';

class Label extends StatelessWidget {
  const Label(
    this.text, {
    super.key,
    this.size = 13,
    this.bold = false,
    this.color,
    this.lines,
  });
  final String text;
  final double size;
  final bool bold;
  final Color? color;
  final int? lines;
  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: lines,
    overflow: lines == null ? null : TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: size,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: color ?? Palette(context).ink,
      height: isFa(context) ? 1.65 : 1.45,
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.color,
    this.border,
    this.padding = const EdgeInsets.all(13),
  });
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? border;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    return Material(
      color: color ?? p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border ?? p.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.accent = 0});
  final String text;
  final int accent;
  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent < 0 ? p.soft : p.tint(accent),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Label(
          text,
          size: 11,
          bold: true,
          color: accent < 0 ? p.muted : p.accent(accent),
        ),
      ),
    );
  }
}

class Section extends StatelessWidget {
  const Section(this.title, {super.key, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext c) => Row(
    children: [
      Expanded(child: Label(title, size: 15, bold: true)),
      if (action != null)
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Label(action!, size: 11, bold: true, color: Palette(c).blue),
              const FigcraftIcon(
                CampusGlyph.chevronRight,
                mirrorInRtl: true,
                size: 15,
              ),
            ],
          ),
        ),
    ],
  );
}
