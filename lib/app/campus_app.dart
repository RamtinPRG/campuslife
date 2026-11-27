import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/store.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/security/lock_page.dart';
import '../shared/theme.dart';
import 'campus_shell.dart';

const campusLocalizations = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

class CampusLife extends ConsumerStatefulWidget {
  const CampusLife({super.key, this.hasPin = false, this.hasBiometric = false});
  final bool hasPin;
  final bool hasBiometric;
  @override
  ConsumerState<CampusLife> createState() => _CampusLifeState();
}

class _CampusLifeState extends ConsumerState<CampusLife> {
  late bool locked = widget.hasPin || widget.hasBiometric;

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(campusProvider);
    final language = store.setting<String>('language');
    final appearance = store.setting<String>('theme');
    return MaterialApp(
      title: 'CampusLife',
      debugShowCheckedModeBanner: false,
      locale: Locale(language),
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: campusLocalizations,
      theme: campusTheme(false, language),
      darkTheme: campusTheme(true, language),
      themeMode: appearance == 'dark'
          ? ThemeMode.dark
          : appearance == 'system'
          ? ThemeMode.system
          : ThemeMode.light,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarDividerColor: Colors.transparent,
                systemNavigationBarContrastEnforced: false,
              ),
          child: child!,
        );
      },
      home: locked
          ? LockPage(
              pin: widget.hasPin,
              biometric: widget.hasBiometric,
              onUnlock: () => setState(() => locked = false),
            )
          : store.setting<bool>('onboarded')
          ? const CampusShell()
          : const OnboardingPage(),
    );
  }
}
