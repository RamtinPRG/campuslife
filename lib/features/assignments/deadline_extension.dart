import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/panels.dart';
import '../calendar/date_picker.dart';

Future<void> extendDeadline(BuildContext c, CampusStore store, Entry item) =>
    showModalBottomSheet<void>(
      context: c,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ExtensionSheet(store, item),
    );

class _ExtensionSheet extends StatefulWidget {
  const _ExtensionSheet(this.store, this.item);
  final CampusStore store;
  final Entry item;
  @override
  State<_ExtensionSheet> createState() => _ExtensionSheetState();
}

class _ExtensionSheetState extends State<_ExtensionSheet> {
  late DateTime date = shiftDay(widget.item.due!, 1);
  final reason = TextEditingController();
  bool saving = false;
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final p = Palette(c);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.viewInsetsOf(c).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Section(tr(c, 'تمدید مهلت تحویل', 'Extend deadline')),
          const SizedBox(height: 8),
          Label(
            widget.item.localized(widget.store.fa),
            color: p.blue,
            bold: true,
          ),
          const SizedBox(height: 16),
          Panel(
            color: p.tint(3),
            onTap: () async {
              final day = await pickDay(c, date);
              if (day == null || !c.mounted) return;
              final t = await showTimePicker(
                context: c,
                initialTime: TimeOfDay.fromDateTime(date),
              );
              if (t != null && mounted) setState(() => date = atTime(day, t));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Label(
                  '${tr(c, 'مهلت جدید', 'New deadline')}: ${dateText(c, date, time: true)}',
                  color: p.accent(3),
                  bold: true,
                ),
                Label(
                  '${tr(c, 'مهلت اولیه', 'Original deadline')}: ${dateText(c, widget.item.date('date'), time: true)}',
                  size: 11,
                  color: p.muted,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: reason,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: tr(c, 'توضیحات (اختیاری)', 'Reason (optional)'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: p.accent(3),
              foregroundColor: p.dark ? Colors.black : Colors.white,
            ),
            onPressed: saving
                ? null
                : () async {
                    if (!date.isAfter(widget.item.due!)) {
                      notice(
                        c,
                        tr(
                          c,
                          'زمان جدید باید بعد از موعد فعلی باشد',
                          'Choose a date after the current deadline',
                        ),
                      );
                      return;
                    }
                    setState(() => saving = true);
                    try {
                      await widget.store.put(
                        widget.item.update(
                          values: {
                            'extensions': [
                              ...widget.item.extensions,
                              {
                                'date': stamp(date),
                                'reason': reason.text.trim(),
                                'logged': stamp(DateTime.now()),
                              },
                            ],
                          },
                        ),
                      );
                      if (c.mounted) Navigator.pop(c);
                    } catch (_) {
                      if (c.mounted) {
                        setState(() => saving = false);
                        notice(
                          c,
                          tr(
                            c,
                            'تمدید ذخیره نشد',
                            'Could not save the extension',
                          ),
                        );
                      }
                    }
                  },
            child: Text(tr(c, 'ثبت تمدید', 'Save extension')),
          ),
        ],
      ),
    );
  }
}
