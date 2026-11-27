part of 'entry_form.dart';

extension _EntryFormSave on _EntryFormState {
  Future<void> save(CampusStore store) async {
    if (busy || !(_form.currentState?.validate() ?? false)) return;
    final c = context;
    final needsParent = kind != Kind.semester && kind != Kind.event;
    final link = parent ?? (kind == Kind.course ? store.active?.id : null);
    if (needsParent && link == null) {
      notice(
        c,
        tr(
          c,
          'ابتدا درس یا نیم‌سال را انتخاب کنید',
          'Select a course or semester first',
        ),
      );
      return;
    }
    if (kind == Kind.session && minutes(start) >= minutes(end)) {
      notice(
        c,
        tr(
          c,
          'پایان باید بعد از شروع باشد',
          'End time must be after start time',
        ),
      );
      return;
    }
    if (kind == Kind.semester &&
        dayOnly(endDate).isBefore(dayOnly(selectedDate))) {
      notice(
        c,
        tr(
          c,
          'پایان باید بعد از شروع باشد',
          'End date must be after start date',
        ),
      );
      return;
    }
    if (kind == Kind.assignment &&
        dayOnly(createdDate).isAfter(dayOnly(selectedDate))) {
      notice(
        c,
        tr(
          c,
          'تاریخ تعریف باید قبل از موعد باشد',
          'Assigned date must be on or before the deadline',
        ),
      );
      return;
    }
    if (existing?.extensions.isNotEmpty == true &&
        !selectedDate.isBefore(
          DateTime.parse(existing!.extensions.first['date'] as String),
        )) {
      notice(
        c,
        tr(
          c,
          'مهلت اولیه باید قبل از آخرین تمدید باشد',
          'The original deadline must precede the last extension',
        ),
      );
      return;
    }
    final e = existing;
    final fa = isFa(c);
    String read(String key) => _fields[key]!.text.trim();
    final displayTitle = kind == Kind.session ? read('place') : read('title');
    final title = !fa && e != null && e.english != e.title
        ? e.title
        : displayTitle;
    final values = <String, dynamic>{
      ...?e?.values,
      'date': stamp(selectedDate),
    };
    if (fa && displayTitle != e?.title) values.remove('en');
    if (!fa && title != displayTitle) values['en'] = displayTitle;
    for (final key in [
      'description',
      'place',
      'instructor',
      'topic',
      'topics',
      'code',
    ]) {
      final value = read(key);
      if (fa) {
        if (value != e?.value(key)) values.remove('${key}En');
        values[key] = value;
      } else if (e?.values.containsKey('${key}En') ?? false) {
        values['${key}En'] = value;
      } else {
        values[key] = value;
      }
    }
    if (kind == Kind.course) {
      values.addAll({
        'color': color,
        'credits': int.parse(latinDigits(read('credits'))),
      });
    }
    if (kind == Kind.session) {
      values.addAll({
        'day': weekday,
        'repeat': repeating,
        'start': minutes(start),
        'end': minutes(end),
        'color': color,
      });
    }
    if (kind == Kind.semester) values['endDate'] = stamp(endDate);
    if (kind == Kind.event) {
      values.addAll({'photo': photo ?? '', 'category': topicCategory});
    }
    if (kind == Kind.assignment) values['created'] = stamp(createdDate);
    if (isActivity(kind)) values['reminder'] = reminder == -2 ? null : reminder;
    if (kind == Kind.assignment || kind == Kind.phase) {
      final remaining = [...?e?.checklist];
      values['checklist'] = _fields['checklist']!.text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .map((line) {
            final old = remaining.indexWhere(
              (record) =>
                  (fa ? record['title'] : record['en'] ?? record['title']) ==
                  line,
            );
            return old < 0
                ? {'title': line, 'done': false}
                : remaining.removeAt(old);
          })
          .toList();
    }
    final item = Entry(
      e?.id ?? store.newId(),
      kind,
      displayTitle.isEmpty ? tr(c, 'کلاس', 'Class') : title,
      parent: link,
      values: values,
    );
    if (kind == Kind.session &&
        store.entries.any(
          (other) => store.isActive(other) && store.conflicts(item, other),
        )) {
      final proceed = await confirm(
        c,
        tr(c, 'تداخل زمانی', 'Schedule conflict'),
        tr(
          c,
          'این جلسه با یک کلاس دیگر هم‌پوشانی دارد. ذخیره شود؟',
          'This session overlaps another class. Save it?',
        ),
        tr(c, 'ذخیره', 'Save'),
      );
      if (!mounted || !proceed) return;
    }
    _updateView(() => busy = true);
    try {
      if (kind == Kind.semester && e == null) {
        await store.startSemester(item);
      } else {
        await store.put(item);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        _updateView(() => busy = false);
        notice(
          context,
          tr(context, 'ذخیره انجام نشد', 'Could not save changes'),
        );
      }
    }
  }
}
