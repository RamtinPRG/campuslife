import 'package:material_ui/material_ui.dart';

import '../../shared/localization.dart';
import '../../shared/widgets/panels.dart';

Future<String?> askPin(BuildContext c, {bool newPin = false}) =>
    showDialog<String>(context: c, builder: (_) => _PinDialog(newPin));

class _PinDialog extends StatefulWidget {
  const _PinDialog(this.newPin);
  final bool newPin;
  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final first = TextEditingController();
  final second = TextEditingController();
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    first.dispose();
    second.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => AlertDialog(
    title: Label(
      widget.newPin
          ? tr(c, 'تنظیم پین', 'Set PIN')
          : tr(c, 'تأیید پین', 'Confirm PIN'),
      size: 16,
      bold: true,
    ),
    content: Form(
      key: form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: first,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              labelText: tr(c, 'پین چهاررقمی', 'Four-digit PIN'),
              counterText: '',
            ),
            validator: (v) =>
                RegExp(r'^[0-9]{4}$').hasMatch(latinDigits(v ?? ''))
                ? null
                : tr(c, 'چهار رقم وارد کنید', 'Enter four digits'),
          ),
          if (widget.newPin) ...[
            const SizedBox(height: 10),
            TextFormField(
              controller: second,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: InputDecoration(
                labelText: tr(c, 'تکرار پین', 'Repeat PIN'),
                counterText: '',
              ),
              validator: (v) => latinDigits(v ?? '') == latinDigits(first.text)
                  ? null
                  : tr(c, 'پین‌ها یکسان نیستند', 'PINs do not match'),
            ),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(c),
        child: Text(tr(c, 'انصراف', 'Cancel')),
      ),
      FilledButton(
        onPressed: () {
          if (form.currentState!.validate()) {
            Navigator.pop(c, latinDigits(first.text));
          }
        },
        child: Text(tr(c, 'تأیید', 'Confirm')),
      ),
    ],
  );
}
