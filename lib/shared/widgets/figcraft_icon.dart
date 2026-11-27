import 'package:material_ui/material_ui.dart';

enum CampusGlyph {
  home,
  timetable,
  courses,
  calendar,
  profile,
  search,
  bell,
  events,
  add,
  filter,
  chevronLeft,
  assignment,
  checklist,
  project,
  exam,
  warning,
  check,
  close,
  clock,
  edit,
  moon,
  semesters,
  globe,
  database,
  lock,
  fingerprint,
  backspace,
  download,
  chevronRight,
  shield,
  upload,
}

class FigcraftIcon extends StatelessWidget {
  const FigcraftIcon(
    this.glyph, {
    super.key,
    this.size = 24,
    this.color,
    this.mirrorInRtl = false,
  });

  final CampusGlyph glyph;
  final double size;
  final Color? color;
  final bool mirrorInRtl;

  @override
  Widget build(BuildContext context) {
    final artwork = Image.asset(
      'assets/figcraft/${glyph == CampusGlyph.chevronLeft ? 'chevron_left' : glyph.name}.png',
      width: size,
      height: size,
      color: color ?? IconTheme.of(context).color,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
    );
    return mirrorInRtl && Directionality.of(context) == TextDirection.rtl
        ? Transform.flip(flipX: true, child: artwork)
        : artwork;
  }
}

// Resolves icons passed through shared rows, empty states, and activity controls.
class CampusIcon extends StatelessWidget {
  const CampusIcon(this.icon, {super.key, this.size, this.color});

  final IconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glyph = switch (icon) {
      Icons.menu_book_outlined => CampusGlyph.courses,
      Icons.schedule => CampusGlyph.clock,
      Icons.checklist => CampusGlyph.checklist,
      Icons.assignment_outlined => CampusGlyph.assignment,
      Icons.folder_outlined => CampusGlyph.project,
      Icons.school_outlined => CampusGlyph.exam,
      Icons.event_outlined => CampusGlyph.events,
      Icons.event_available_outlined => CampusGlyph.calendar,
      Icons.layers_outlined => CampusGlyph.semesters,
      Icons.notifications_none => CampusGlyph.bell,
      Icons.backup_outlined => CampusGlyph.database,
      Icons.search => CampusGlyph.search,
      Icons.calendar_today_outlined => CampusGlyph.calendar,
      Icons.language => CampusGlyph.globe,
      Icons.translate => CampusGlyph.globe,
      _ => null,
    };
    if (glyph == null) return Icon(icon, size: size, color: color);
    return FigcraftIcon(
      glyph,
      size: size ?? IconTheme.of(context).size ?? 24,
      color: color,
    );
  }
}
