import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/platform.dart';
import '../data/store.dart';
import '../shared/theme.dart';
import '../shared/widgets/campus_logo.dart';
import '../shared/widgets/panels.dart';
import 'campus_app.dart';

class CampusBootstrap extends StatefulWidget {
  const CampusBootstrap({super.key});
  @override
  State<CampusBootstrap> createState() => _CampusBootstrapState();
}

class _CampusBootstrapState extends State<CampusBootstrap> {
  late Future<({CampusStore store, bool pin, bool biometric})> startup =
      start();

  Future<({CampusStore store, bool pin, bool biometric})> start() async {
    final store = await CampusStore.open();
    final options = await Future.wait([
      CampusPlatform.secure('hasPin'),
      CampusPlatform.secure('hasBiometric'),
    ]);
    unawaited(store.syncReminders());
    return (store: store, pin: options[0], biometric: options[1]);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: startup,
    builder: (context, snapshot) {
      final ready = snapshot.data;
      if (ready != null) {
        return ProviderScope(
          overrides: [campusProvider.overrideWith((ref) => ready.store)],
          child: CampusLife(hasPin: ready.pin, hasBiometric: ready.biometric),
        );
      }
      return CampusSplash(
        onRetry: snapshot.hasError
            ? () => setState(() => startup = start())
            : null,
      );
    },
  );
}

class CampusSplash extends StatelessWidget {
  const CampusSplash({
    super.key,
    this.onRetry,
    this.themeMode = ThemeMode.system,
  });

  final VoidCallback? onRetry;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: campusTheme(false, 'fa'),
    darkTheme: campusTheme(true, 'fa'),
    debugShowCheckedModeBanner: false,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa'), Locale('en')],
    localizationsDelegates: campusLocalizations,
    themeMode: themeMode,
    home: Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CampusLogo(size: 112),
            const SizedBox(height: 16),
            if (onRetry != null) ...[
              const Label('بارگذاری داده‌ها انجام نشد', bold: true),
              TextButton(onPressed: onRetry, child: const Text('تلاش دوباره')),
            ] else
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
      ),
    ),
  );
}
