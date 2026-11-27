import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/platform.dart';
import '../../data/store.dart';
import '../../shared/entry_labels.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../academics/record_routes.dart';
import '../editor/entry_kind_picker.dart';
import '../editor/field_options.dart';
import '../profile/setting_row.dart';
import '../../shared/widgets/figcraft_icon.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final store = ref.watch(campusProvider);
    final p = Palette(c);
    final alerts = store.setting<bool>('alerts');
    final lead = store.setting<int>('reminder');
    final upcoming = store.activities.where(
      (e) =>
          !e.complete &&
          e.due != null &&
          e.number('reminder', lead) >= 0 &&
          e.due!.isAfter(DateTime.now()),
    );
    final last = store.lastBackup;
    return Scaffold(
      appBar: Heading(
        tr(c, 'یادآورها و اعلان‌ها', 'Notifications'),
        back: true,
        subtitle: tr(c, 'اعلان‌های محلی', 'Local reminders'),
      ),
      body: PageList(
        children: [
          if (alerts && upcoming.isEmpty)
            EmptyCard(
              tr(c, 'یادآوری پیش رو وجود ندارد', 'No upcoming reminders'),
              icon: Icons.notifications_none,
            ),
          if (alerts)
            for (final item in upcoming) ...[
              Panel(
                onTap: () => openRecord(c, store, item),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: p.tint(entryAccent(item)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: CampusIcon(
                        kindIcon(item.kind),
                        size: 19,
                        color: p.accent(entryAccent(item)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Label(item.localized(store.fa), size: 12, bold: true),
                          Label(
                            dateText(c, item.due, time: true),
                            size: 10,
                            color: p.muted,
                          ),
                        ],
                      ),
                    ),
                    Tag(
                      reminderName(c, item.number('reminder', lead)),
                      accent: entryAccent(item),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          if (last != null)
            SettingRow(
              icon: Icons.backup_outlined,
              title: tr(c, 'پشتیبان‌گیری موفق', 'Backup saved'),
              value: dateText(c, last, time: true),
            ),
          Section(tr(c, 'تنظیمات اعلان', 'Notification settings')),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Label(
                tr(c, 'یادآورهای دستگاه', 'Device reminders'),
                bold: true,
              ),
              value: alerts,
              onChanged: (value) async {
                await store.set({'alerts': value});
                if (value && c.mounted) await enableNotifications(c);
              },
            ),
          ),
          const SizedBox(height: 10),
          if (alerts)
            OutlinedButton(
              onPressed: () => enableNotifications(c),
              child: Text(
                tr(c, 'مجوز اعلان دستگاه', 'Allow device notifications'),
              ),
            ),
          if (store.reminderFailure)
            Label(
              tr(
                c,
                'زمان‌بندی برخی اعلان‌ها انجام نشد',
                'Some reminders could not be scheduled',
              ),
              color: p.red,
            ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            initialValue: lead,
            decoration: InputDecoration(
              labelText: tr(c, 'زمان پیش‌فرض', 'Default lead time'),
            ),
            items: [
              for (final i in reminderValues.where((i) => i >= 0))
                DropdownMenuItem(value: i, child: Text(reminderName(c, i))),
            ],
            onChanged: (v) {
              if (v != null) store.set({'reminder': v});
            },
          ),
        ],
      ),
    );
  }
}

Future<void> enableNotifications(BuildContext c) async {
  try {
    final enabled = await CampusPlatform.requestAlerts();
    if (!enabled && c.mounted) {
      notice(
        c,
        tr(
          c,
          'مجوز اعلان در تنظیمات دستگاه لازم است',
          'Allow notifications in Android settings',
        ),
      );
    }
  } catch (_) {
    if (c.mounted) {
      notice(
        c,
        tr(
          c,
          'اعلان دستگاه در دسترس نیست',
          'Device notifications are unavailable',
        ),
      );
    }
  }
}
