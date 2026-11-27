import 'package:material_ui/material_ui.dart';

class Palette {
  Palette(BuildContext context)
    : dark = Theme.of(context).brightness == Brightness.dark;
  final bool dark;
  Color get background =>
      dark ? const Color(0xff10141d) : const Color(0xfff8fafc);
  Color get surface => dark ? const Color(0xff171e2a) : Colors.white;
  Color get ink => dark ? const Color(0xfff1f5f9) : const Color(0xff0f172a);
  Color get muted => dark ? const Color(0xffaab6c5) : const Color(0xff475569);
  Color get line => dark ? const Color(0xff303b4c) : const Color(0xffe2e8f0);
  Color get soft => dark ? const Color(0xff202a39) : const Color(0xfff1f5f9);
  Color get blue => accent(0);
  Color get blueBg => tint(0);
  Color get red => accent(4);
  Color accent(int index) => (dark
      ? const [
          Color(0xff8ab4f8),
          Color(0xff5eead4),
          Color(0xffc084fc),
          Color(0xfffbbf24),
          Color(0xfff87171),
          Color(0xff4ade80),
        ]
      : const [
          Color(0xff2563eb),
          Color(0xff0d9488),
          Color(0xff7c3aed),
          Color(0xffb45309),
          Color(0xffb91c1c),
          Color(0xff15803d),
        ])[index.clamp(0, 5)];
  Color tint(int index) => (dark
      ? const [
          Color(0xff233b63),
          Color(0xff123a38),
          Color(0xff322654),
          Color(0xff46351a),
          Color(0xff451a1a),
          Color(0xff14422a),
        ]
      : const [
          Color(0xffeff6ff),
          Color(0xfff0fdfa),
          Color(0xfff5f3ff),
          Color(0xfffffbeb),
          Color(0xfffef2f2),
          Color(0xfff0fdf4),
        ])[index.clamp(0, 5)];
}

ThemeData campusTheme(bool dark, String language) {
  final brightness = dark ? Brightness.dark : Brightness.light;
  final surface = dark ? const Color(0xff171e2a) : Colors.white;
  final outline = dark ? const Color(0xff303b4c) : const Color(0xffe2e8f0);
  final primary = dark ? const Color(0xff8ab4f8) : const Color(0xff2563eb);
  final ink = dark ? const Color(0xfff1f5f9) : const Color(0xff0f172a);
  final scheme =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        onPrimary: dark ? const Color(0xff10223d) : Colors.white,
        primaryContainer: dark
            ? const Color(0xff233b63)
            : const Color(0xffeff6ff),
        surface: surface,
        onSurface: ink,
        outlineVariant: outline,
        onSurfaceVariant: dark
            ? const Color(0xffaab6c5)
            : const Color(0xff475569),
      );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: outline),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: language == 'fa' ? 'B Nazanin' : 'Inter',
    fontFamilyFallback: const ['Inter'],
    useMaterial3: true,
    scaffoldBackgroundColor: dark
        ? const Color(0xff10141d)
        : const Color(0xfff8fafc),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: border,
      enabledBorder: border,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(0, 44),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      showDragHandle: true,
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 600),
    ),
  );
}
