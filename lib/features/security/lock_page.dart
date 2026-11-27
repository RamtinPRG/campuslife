import 'package:material_ui/material_ui.dart';

import '../../data/platform.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/campus_logo.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../../shared/widgets/figcraft_icon.dart';

class LockPage extends StatefulWidget {
  const LockPage({
    super.key,
    required this.pin,
    required this.biometric,
    required this.onUnlock,
  });
  final bool pin;
  final bool biometric;
  final VoidCallback onUnlock;
  @override
  State<LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<LockPage> {
  String entered = '';
  bool busy = false;
  bool invalid = false;
  Future<void> type(String digit) async {
    if (busy) return;
    setState(() {
      invalid = false;
      entered += digit;
    });
    if (entered.length != 4) return;
    setState(() => busy = true);
    final ok = await CampusPlatform.secure('checkPin', entered);
    if (!mounted) return;
    if (ok) {
      widget.onUnlock();
    } else {
      setState(() {
        entered = '';
        busy = false;
        invalid = true;
      });
    }
  }

  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    return Scaffold(
      body: SafeArea(
        child: PageList(
          padding: const EdgeInsets.fromLTRB(20, 44, 20, 24),
          children: [
            const Center(child: CampusLogo(size: 76)),
            const SizedBox(height: 12),
            Center(
              child: Label(
                tr(c, 'ورود به کمپس‌لایف', 'Unlock CampusLife'),
                size: 20,
                bold: true,
              ),
            ),
            if (widget.pin) ...[
              const SizedBox(height: 6),
              Center(
                child: Label(
                  tr(c, 'پین ۴ رقمی را وارد کنید', 'Enter your four-digit PIN'),
                  size: 13,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (i) => Container(
                    height: 14,
                    width: 14,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < entered.length ? p.blue : p.surface,
                      border: Border.all(color: p.line),
                    ),
                  ),
                ),
              ),
              if (invalid)
                Center(
                  child: Label(
                    tr(
                      c,
                      'پین تأیید نشد. کمی بعد دوباره تلاش کنید.',
                      'PIN was rejected. Wait briefly and try again.',
                    ),
                    color: p.red,
                    size: 11,
                  ),
                ),
              const SizedBox(height: 18),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    for (final keys in [
                      ['1', '2', '3'],
                      ['4', '5', '6'],
                      ['7', '8', '9'],
                      ['', '0', 'back'],
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final key in keys)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: SizedBox(
                                  width: 62,
                                  height: 60,
                                  child: key.isEmpty
                                      ? const SizedBox.shrink()
                                      : OutlinedButton(
                                          onPressed: busy
                                              ? null
                                              : () {
                                                  if (key == 'back') {
                                                    if (entered.isNotEmpty) {
                                                      setState(
                                                        () => entered = entered
                                                            .substring(
                                                              0,
                                                              entered.length -
                                                                  1,
                                                            ),
                                                      );
                                                    }
                                                  } else {
                                                    type(key);
                                                  }
                                                },
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: p.surface,
                                            padding: EdgeInsets.zero,
                                          ),
                                          child: key == 'back'
                                              ? const FigcraftIcon(
                                                  CampusGlyph.backspace,
                                                )
                                              : Label(
                                                  digits(c, key),
                                                  size: 20,
                                                  bold: true,
                                                ),
                                        ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (widget.biometric)
              Center(
                child: TextButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          setState(() => busy = true);
                          final ok = await CampusPlatform.secure(
                            'unlockBiometric',
                          );
                          if (!mounted) return;
                          setState(() => busy = false);
                          if (ok) {
                            widget.onUnlock();
                          } else if (c.mounted) {
                            notice(
                              c,
                              tr(
                                c,
                                'احراز هویت انجام نشد',
                                'Biometric authentication did not complete',
                              ),
                            );
                          }
                        },
                  icon: const FigcraftIcon(CampusGlyph.fingerprint),
                  label: Text(tr(c, 'ورود با اثر انگشت', 'Biometric unlock')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
