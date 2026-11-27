import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/widgets/page_layout.dart';
import 'setting_row.dart';

class LanguagePage extends ConsumerWidget {
  const LanguagePage({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final store = ref.watch(campusProvider);
    return Scaffold(
      appBar: Heading(tr(c, 'زبان و تقویم', 'Language & calendar'), back: true),
      body: PageList(
        children: [
          SettingRow(
            icon: Icons.translate,
            title: 'فارسی',
            value: store.fa ? '✓' : null,
            onTap: () => store.set({'language': 'fa'}),
          ),
          SettingRow(
            icon: Icons.translate,
            title: 'English',
            value: store.fa ? null : '✓',
            onTap: () => store.set({'language': 'en'}),
          ),
          DropdownButtonFormField<int>(
            initialValue: store.setting<int>('weekStart'),
            decoration: InputDecoration(
              labelText: tr(c, 'ابتدای هفته', 'First day of week'),
            ),
            items: List.generate(
              7,
              (i) => DropdownMenuItem(value: i, child: Text(weekDay(c, i))),
            ),
            onChanged: (i) {
              if (i != null) store.set({'weekStart': i});
            },
          ),
        ],
      ),
    );
  }
}
