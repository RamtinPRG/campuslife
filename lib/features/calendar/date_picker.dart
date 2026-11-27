import 'package:material_ui/material_ui.dart';

import '../../shared/localization.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/panels.dart';
import 'date_grid.dart';

Future<DateTime?> pickDay(BuildContext c, DateTime initial) {
  return showDialog<DateTime>(context: c, builder: (_) => _DateDialog(initial));
}

class _DateDialog extends StatefulWidget {
  const _DateDialog(this.initial);
  final DateTime initial;
  @override
  State<_DateDialog> createState() => _DateDialogState();
}

class _DateDialogState extends State<_DateDialog> {
  late DateTime day = widget.initial;
  late DateTime shown = widget.initial;

  @override
  Widget build(BuildContext c) => AlertDialog(
    title: Label(tr(c, 'انتخاب تاریخ', 'Select a date'), size: 17, bold: true),
    contentPadding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
    content: SizedBox(
      width: 350,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MonthControls(
            shown,
            (offset) => setState(() => shown = monthStart(c, shown, offset)),
          ),
          DateGrid(
            shown: shown,
            selected: day,
            onDay: (d) => setState(() => day = d),
          ),
          Label(
            dateText(c, day, year: true),
            color: Palette(c).blue,
            bold: true,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(c),
        child: Text(tr(c, 'انصراف', 'Cancel')),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(c, day),
        child: Text(tr(c, 'تأیید', 'Confirm')),
      ),
    ],
  );
}
