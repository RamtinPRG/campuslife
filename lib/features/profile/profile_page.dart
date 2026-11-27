import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/platform.dart';
import '../../data/store.dart';
import '../../shared/entry_text.dart';
import '../../shared/image_bytes.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../backup/backup_page.dart';
import '../reminders/notifications_page.dart';
import '../security/pin_dialog.dart';
import '../semesters/semester_page.dart';
import 'language_page.dart';
import 'profile_editor.dart';
import 'setting_row.dart';
import '../../shared/widgets/figcraft_icon.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool pin = false;
  bool biometric = false;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final results = await Future.wait([
      CampusPlatform.secure('hasPin'),
      CampusPlatform.secure('hasBiometric'),
    ]);
    if (mounted) {
      setState(() {
        pin = results[0];
        biometric = results[1];
      });
    }
  }

  Future<void> togglePin(bool enable) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final value = await askPin(context, newPin: enable);
      if (value == null || !mounted) return;
      final success = enable
          ? await CampusPlatform.secure('setPin', value)
          : await CampusPlatform.secure('checkPin', value) &&
                await CampusPlatform.secure('clearPin');
      if (!mounted) return;
      if (!success) {
        notice(
          context,
          tr(context, 'پین بررسی یا ذخیره نشد', 'Could not verify or save PIN'),
        );
      }
      await refresh();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> toggleBiometric(bool enable) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (enable && !pin) {
        final value = await askPin(context, newPin: true);
        if (value == null || !mounted) return;
        final keepPin = await CampusPlatform.secure('setPin', value);
        if (!keepPin) {
          if (mounted) {
            notice(
              context,
              tr(
                context,
                'پین پشتیبان ذخیره نشد',
                'Could not save the fallback PIN',
              ),
            );
          }
          return;
        }
      }
      final success = await CampusPlatform.secure(
        enable ? 'enableBiometric' : 'disableBiometric',
      );
      if (!mounted) return;
      if (!success) {
        notice(
          context,
          tr(
            context,
            'احراز هویت زیست‌سنجی در دسترس نیست یا لغو شد',
            'Biometrics are unavailable or were cancelled',
          ),
        );
      }
      await refresh();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final p = Palette(c);
    final avatar = imageBytes(store.exportProfileImage);
    final theme = [
      'light',
      'dark',
      'system',
    ].indexOf(store.setting<String>('theme'));
    return PageList(
      children: [
        Panel(
          onTap: () => openAppPage(c, const ProfileEditor()),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: p.blueBg,
                  foregroundColor: p.blue,
                  foregroundImage: avatar == null ? null : MemoryImage(avatar),
                  child: const FigcraftIcon(CampusGlyph.profile, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(
                        store.setting<String>(store.fa ? 'name' : 'nameEn'),
                        size: 15,
                        bold: true,
                      ),
                      Label(
                        joined([
                          store.setting<String>(store.fa ? 'major' : 'majorEn'),
                          if (store.setting<String>('gpa').isNotEmpty)
                            '${tr(c, 'معدل', 'GPA')} ${digits(c, store.setting<String>('gpa'))}',
                        ]),
                        size: 11,
                        color: p.muted,
                      ),
                      if (store.setting<String>('student').isNotEmpty)
                        Label(
                          '${tr(c, 'شماره دانشجویی', 'Student ID')}: ${digits(c, store.setting<String>('student'))}',
                          size: 11,
                          color: p.blue,
                        ),
                    ],
                  ),
                ),
                FigcraftIcon(CampusGlyph.edit, size: 17, color: p.muted),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              FigcraftIcon(CampusGlyph.moon, color: p.blue, size: 18),
              const SizedBox(width: 7),
              Expanded(
                child: Label(
                  tr(c, 'پوسته ظاهری', 'Appearance'),
                  bold: true,
                  size: 11,
                ),
              ),
              Flexible(
                flex: 2,
                child: ChoiceRow(
                  [
                    tr(c, 'روشن', 'Light'),
                    tr(c, 'تاریک', 'Dark'),
                    tr(c, 'سیستم', 'System'),
                  ],
                  theme,
                  (i) => store.set({
                    'theme': ['light', 'dark', 'system'][i],
                  }),
                  fill: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SettingRow(
          icon: Icons.layers_outlined,
          title: tr(c, 'مدیریت نیم‌سال‌ها', 'Semesters'),
          value: store.active?.localized(store.fa),
          onTap: () => openAppPage(c, const SemestersPage()),
        ),
        SettingRow(
          icon: Icons.language,
          title: tr(c, 'زبان و تقویم', 'Language & calendar'),
          value: store.fa ? 'فارسی' : 'English',
          onTap: () => openAppPage(c, const LanguagePage()),
        ),
        SettingRow(
          icon: Icons.backup_outlined,
          title: tr(c, 'پشتیبان‌گیری', 'Backup'),
          value: tr(c, 'پشتیبان و بازیابی', 'Export & restore'),
          onTap: () => openAppPage(c, const DataPage()),
        ),
        const SizedBox(height: 4),
        Section(tr(c, 'امنیت و ورود', 'App lock')),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: FigcraftIcon(CampusGlyph.lock, color: p.blue),
            title: Label(tr(c, 'ورود با پین', 'Unlock with PIN'), bold: true),
            value: pin,
            onChanged: busy || (pin && biometric) ? null : togglePin,
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: FigcraftIcon(CampusGlyph.fingerprint, color: p.blue),
            title: Label(
              tr(c, 'ورود با اثر انگشت', 'Biometric unlock'),
              bold: true,
            ),
            value: biometric,
            onChanged: busy ? null : toggleBiometric,
          ),
        ),
        const SizedBox(height: 12),
        SettingRow(
          icon: Icons.notifications_none,
          title: tr(c, 'تنظیمات یادآوری', 'Reminder settings'),
          onTap: () => openAppPage(c, const NotificationsPage()),
        ),
      ],
    );
  }
}
