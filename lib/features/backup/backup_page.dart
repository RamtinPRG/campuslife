import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/platform.dart';
import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../../shared/widgets/figcraft_icon.dart';

class DataPage extends ConsumerStatefulWidget {
  const DataPage({super.key});
  @override
  ConsumerState<DataPage> createState() => _DataPageState();
}

class _DataPageState extends ConsumerState<DataPage> {
  bool busy = false;
  @override
  Widget build(BuildContext c) {
    final store = ref.watch(campusProvider);
    final p = Palette(c);
    final backup = store.exportData();
    return Scaffold(
      appBar: Heading(
        tr(c, 'مدیریت داده‌ها', 'Data management'),
        back: true,
        subtitle: tr(c, 'ذخیره‌سازی آفلاین', 'Offline storage'),
      ),
      body: PageList(
        children: [
          Panel(
            color: p.tint(1),
            child: Row(
              children: [
                FigcraftIcon(CampusGlyph.shield, color: p.accent(1)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(
                        tr(c, 'حریم خصوصی محلی', 'On-device privacy'),
                        bold: true,
                        color: p.accent(1),
                      ),
                      Label(
                        tr(
                          c,
                          'تمام داده‌ها روی گوشی شما ذخیره می‌شوند.',
                          'Your data is stored on this device.',
                        ),
                        size: 11,
                        color: p.accent(1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Label(tr(c, 'وضعیت حافظه', 'Storage summary'), bold: true),
                Label(
                  '${digits(c, (utf8.encode(backup).length / 1024).toStringAsFixed(1))} KB • ${digits(c, store.courses.length)} ${tr(c, 'درس', 'courses')} • ${digits(c, store.activities.where((e) => e.kind == Kind.assignment).length)} ${tr(c, 'تمرین', 'assignments')}',
                  size: 11,
                  color: p.muted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Label(tr(c, 'خروجی پشتیبان', 'Export backup'), bold: true),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: busy ? null : () => perform(store, true),
                  icon: const FigcraftIcon(CampusGlyph.download),
                  label: Text(tr(c, 'دریافت فایل JSON', 'Save JSON backup')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Label(tr(c, 'بازیابی اطلاعات', 'Restore data'), bold: true),
                const SizedBox(height: 6),
                FilledButton.tonalIcon(
                  onPressed: busy ? null : () => perform(store, false),
                  icon: const FigcraftIcon(CampusGlyph.upload),
                  label: Text(tr(c, 'انتخاب فایل JSON', 'Choose JSON backup')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> perform(CampusStore store, bool export) async {
    setState(() => busy = true);
    try {
      if (export) {
        final ok = await CampusPlatform.saveBackup(store.exportData());
        if (ok && mounted) {
          await store.set({'lastBackup': stamp(DateTime.now())});
          if (mounted) {
            notice(
              context,
              tr(context, 'فایل پشتیبان ذخیره شد', 'Backup saved'),
            );
          }
        }
      } else {
        final raw = await CampusPlatform.openBackup();
        if (raw == null || !mounted) return;
        final ok = await confirm(
          context,
          tr(context, 'بازیابی پشتیبان؟', 'Restore backup?'),
          tr(
            context,
            'داده‌های فعلی با محتوای فایل جایگزین می‌شوند.',
            'This replaces the current data with the contents of the file.',
          ),
          tr(context, 'بازیابی', 'Restore'),
        );
        if (!ok || !mounted) return;
        await store.importData(raw);
        if (mounted) {
          notice(context, tr(context, 'بازیابی انجام شد', 'Backup restored'));
        }
      }
    } catch (_) {
      if (mounted) {
        notice(
          context,
          tr(
            context,
            'عملیات پشتیبان‌گیری انجام نشد',
            'Could not process the backup',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
