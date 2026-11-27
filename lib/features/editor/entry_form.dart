import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/store.dart';
import '../../shared/entry_labels.dart';
import '../../shared/image_bytes.dart';
import '../../shared/localization.dart';
import '../../shared/navigation.dart';
import '../../shared/theme.dart';
import '../../shared/widgets/choice_row.dart';
import '../../shared/widgets/page_layout.dart';
import '../../shared/widgets/panels.dart';
import '../calendar/date_picker.dart';
import 'field_options.dart';
import '../../shared/widgets/figcraft_icon.dart';

part 'entry_form_fields.dart';
part 'entry_form_save.dart';

Future<void> editEntry(
  BuildContext c,
  Kind kind, {
  Entry? entry,
  String? parent,
  DateTime? initialDate,
}) => Navigator.of(c).push<void>(
  MaterialPageRoute(
    builder: (_) => EntryForm(
      kind: kind,
      entry: entry,
      parent: parent,
      initialDate: initialDate,
    ),
  ),
);

class EntryForm extends ConsumerStatefulWidget {
  const EntryForm({
    super.key,
    required this.kind,
    this.entry,
    this.parent,
    this.initialDate,
  });
  final Kind kind;
  final Entry? entry;
  final String? parent;
  final DateTime? initialDate;
  @override
  ConsumerState<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<EntryForm> {
  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{};
  String? parent;
  late DateTime selectedDate;
  late DateTime endDate;
  late DateTime createdDate;
  late TimeOfDay start;
  late TimeOfDay end;
  late bool repeating;
  late int weekday;
  late int color;
  late int reminder;
  late String topicCategory;
  String? photo;
  bool loaded = false;
  bool busy = false;

  Kind get kind => widget.kind;
  Entry? get existing => widget.entry;
  TimeOfDay time(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  int minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    final e = existing;
    final fa = isFa(context);
    final initial = widget.initialDate ?? DateTime.now();
    parent = e?.parent ?? widget.parent;
    selectedDate =
        e?.date('date') ??
        (kind == Kind.assignment || kind == Kind.phase
            ? atTime(initial, const TimeOfDay(hour: 23, minute: 59))
            : atTime(initial, TimeOfDay.fromDateTime(initial)));
    endDate = e?.date('endDate') ?? shiftDay(initial, 120);
    createdDate = e?.date('created') ?? DateTime.now();
    start = time(e?.number('start', 480) ?? 480);
    end = time(e?.number('end', 600) ?? 600);
    weekday = e?.number('day', weekdayIndex(initial)) ?? weekdayIndex(initial);
    color =
        e?.number(
          'color',
          ref.read(campusProvider).find(parent)?.number('color') ?? 0,
        ) ??
        ref.read(campusProvider).find(parent)?.number('color') ??
        0;
    reminder = e?.number('reminder', -2) ?? -2;
    repeating = e == null || e.flag('repeat');
    topicCategory = e?.value('category', 'personal') ?? 'personal';
    photo = e?.value('photo');
    void field(String key, String value) =>
        _fields[key] = TextEditingController(text: value);
    field('title', e?.localized(fa) ?? '');
    for (final key in [
      'description',
      'place',
      'instructor',
      'topic',
      'topics',
      'code',
    ]) {
      field(key, e?.value(fa ? key : '${key}En', e.value(key)) ?? '');
    }
    field('credits', '${e?.number('credits', 3) ?? 3}');
    field(
      'checklist',
      e?.checklist
              .map(
                (item) =>
                    (!fa ? item['en'] ?? item['title'] : item['title'])
                        as String,
              )
              .join('\n') ??
          '',
    );
  }

  @override
  void dispose() {
    for (final item in _fields.values) {
      item.dispose();
    }
    super.dispose();
  }

  Widget input(
    BuildContext c,
    String name,
    String label, {
    bool required = false,
    int lines = 1,
    bool number = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: _fields[name],
      minLines: lines,
      maxLines: lines + (lines > 1 ? 2 : 0),
      keyboardType: number
          ? TextInputType.number
          : lines > 1
          ? TextInputType.multiline
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: lines > 1,
      ),
      validator: (text) {
        final s = text?.trim() ?? '';
        if (required && s.isEmpty) {
          return tr(c, 'این فیلد ضروری است', 'This field is required');
        }
        final n = int.tryParse(latinDigits(s));
        if (number && (n == null || n < 0 || n > 30)) {
          return tr(
            c,
            'عدد بین ۰ و ۳۰ وارد کنید',
            'Enter a number from 0 to 30',
          );
        }
        return null;
      },
    ),
  );

  Widget option(
    BuildContext c,
    String title,
    String value,
    VoidCallback tap, {
    IconData icon = Icons.calendar_today_outlined,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Panel(
      onTap: tap,
      child: Row(
        children: [
          CampusIcon(icon, color: Palette(c).blue, size: 19),
          const SizedBox(width: 9),
          Expanded(child: Label(title, bold: true)),
          Flexible(child: Label(value, color: Palette(c).muted, size: 12)),
        ],
      ),
    ),
  );

  Future<void> dateChoice({
    bool withTime = false,
    bool isEnd = false,
    bool created = false,
  }) async {
    final original = created
        ? createdDate
        : isEnd
        ? endDate
        : selectedDate;
    final d = await pickDay(context, original);
    if (d == null || !mounted) return;
    final t = withTime
        ? await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(original),
          )
        : TimeOfDay.fromDateTime(original);
    if (t == null || !mounted) return;
    setState(() {
      final date = atTime(d, t);
      if (created) {
        createdDate = date;
      } else if (isEnd) {
        endDate = date;
      } else {
        selectedDate = date;
        if (!repeating && kind == Kind.session) weekday = weekdayIndex(date);
      }
    });
  }

  Future<void> timeChoice(bool startTime) async {
    final result = await showTimePicker(
      context: context,
      initialTime: startTime ? start : end,
    );
    if (result == null || !mounted) return;
    setState(() {
      if (startTime) {
        start = result;
      } else {
        end = result;
      }
    });
  }

  Future<void> selectPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 960,
        maxHeight: 960,
        imageQuality: 72,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (mounted) setState(() => photo = base64Encode(bytes));
    } catch (_) {
      if (mounted) {
        notice(
          context,
          tr(context, 'انتخاب تصویر ممکن نبود', 'Could not select an image'),
        );
      }
    }
  }

  void _updateView(VoidCallback update) => setState(update);

  @override
  Widget build(BuildContext c) =>
      buildEntryFields(c, ref.watch(campusProvider));
}
