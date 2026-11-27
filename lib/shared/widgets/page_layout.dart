import 'package:material_ui/material_ui.dart';

import '../localization.dart';
import '../theme.dart';
import 'panels.dart';
import 'figcraft_icon.dart';

class Heading extends StatelessWidget implements PreferredSizeWidget {
  const Heading(
    this.title, {
    super.key,
    this.subtitle,
    this.back = false,
    this.actions = const [],
  });
  final String title;
  final String? subtitle;
  final bool back;
  final List<Widget> actions;
  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SizedBox(
              height: 72,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (back) ...[
                      IconAction(
                        icon: const FigcraftIcon(
                          CampusGlyph.chevronLeft,
                          size: 19,
                          mirrorInRtl: true,
                        ),
                        label: tr(c, 'بازگشت', 'Back'),
                        onTap: () => Navigator.maybePop(c),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Label(title, size: 17, bold: true, lines: 1),
                          if (subtitle != null)
                            Label(
                              subtitle!,
                              size: 11,
                              color: p.muted,
                              lines: 1,
                            ),
                        ],
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IconAction extends StatelessWidget {
  const IconAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final Widget icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 4),
    child: IconButton.filledTonal(
      tooltip: label,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Palette(c).soft,
        foregroundColor: Palette(c).ink,
      ),
      icon: icon,
    ),
  );
}

class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 24),
  });
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext c) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: ListView(padding: padding, children: children),
    ),
  );
}

class EmptyCard extends StatelessWidget {
  const EmptyCard(this.text, {super.key, this.icon = Icons.inbox_outlined});
  final String text;
  final IconData icon;
  @override
  Widget build(BuildContext c) => Panel(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            CampusIcon(icon, size: 27, color: Palette(c).muted),
            const SizedBox(height: 9),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: Palette(c).muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}
