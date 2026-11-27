part of 'entry_form.dart';

extension _EntryFormFields on _EntryFormState {
  Widget buildEntryFields(BuildContext c, CampusStore store) {
    final usesCourse =
        kind != Kind.course &&
        kind != Kind.semester &&
        kind != Kind.phase &&
        kind != Kind.event;
    final editing = existing != null;
    final heading =
        '${editing ? tr(c, 'ویرایش', 'Edit') : tr(c, 'افزودن', 'Add')} ${kindName(c, kind)}';
    final p = Palette(c);
    final image = imageBytes(photo);
    return Scaffold(
      appBar: Heading(heading, back: true),
      body: Form(
        key: _form,
        child: PageList(
          children: [
            if (kind != Kind.session)
              input(c, 'title', tr(c, 'عنوان', 'Title'), required: true),
            if (usesCourse && (parent == null || !editing))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: parent,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: tr(c, 'درس', 'Course'),
                  ),
                  items: [
                    for (final course in store.courses)
                      DropdownMenuItem(
                        value: course.id,
                        child: Label(course.localized(store.fa)),
                      ),
                  ],
                  onChanged: (value) => _updateView(() {
                    parent = value;
                    if (kind == Kind.session) {
                      color = store.find(value)?.number('color') ?? 0;
                    }
                  }),
                  validator: (value) => value == null
                      ? tr(c, 'یک درس انتخاب کنید', 'Select a course')
                      : null,
                ),
              ),
            if (kind == Kind.course) ...[
              input(c, 'instructor', tr(c, 'استاد', 'Instructor')),
              input(c, 'code', tr(c, 'کد درس', 'Course code')),
              input(
                c,
                'credits',
                tr(c, 'تعداد واحد', 'Credits'),
                required: true,
                number: true,
              ),
            ],
            if (kind == Kind.course || kind == Kind.session) ...[
              Label(tr(c, 'رنگ', 'Color'), bold: true),
              Wrap(
                spacing: 7,
                children: List.generate(
                  6,
                  (i) => IconButton(
                    tooltip: digits(c, i + 1),
                    onPressed: () => _updateView(() => color = i),
                    icon: CircleAvatar(
                      radius: 15,
                      backgroundColor: p.accent(i),
                      child: i == color
                          ? const FigcraftIcon(
                              CampusGlyph.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (kind == Kind.session) ...[
              SwitchListTile(
                title: Text(tr(c, 'تکرار هفتگی', 'Repeat weekly')),
                value: repeating,
                onChanged: (value) => _updateView(() {
                  repeating = value;
                  if (!value) weekday = weekdayIndex(selectedDate);
                }),
              ),
              if (repeating) ...[
                ChoiceRow(
                  List.generate(7, (i) => weekDay(c, i)),
                  weekday,
                  (i) => _updateView(() => weekday = i),
                ),
                const SizedBox(height: 12),
              ] else
                option(
                  c,
                  tr(c, 'روز کلاس', 'Class date'),
                  dateText(c, selectedDate, year: true),
                  dateChoice,
                ),
              option(
                c,
                tr(c, 'شروع', 'Start time'),
                clock(c, minutes(start)),
                () => timeChoice(true),
                icon: Icons.schedule,
              ),
              option(
                c,
                tr(c, 'پایان', 'End time'),
                clock(c, minutes(end)),
                () => timeChoice(false),
                icon: Icons.schedule,
              ),
              input(
                c,
                'instructor',
                tr(c, 'استاد جلسه (اختیاری)', 'Session instructor (optional)'),
              ),
              input(c, 'topic', tr(c, 'مبحث', 'Topic')),
            ],
            if (kind == Kind.assignment)
              option(
                c,
                tr(c, 'تاریخ تعریف', 'Assigned on'),
                dateText(c, createdDate, year: true),
                () => dateChoice(created: true),
              ),
            if (kind != Kind.course &&
                kind != Kind.session &&
                kind != Kind.project)
              option(
                c,
                kind == Kind.semester
                    ? tr(c, 'آغاز نیم‌سال', 'Semester start')
                    : kind == Kind.assignment || kind == Kind.phase
                    ? tr(c, 'مهلت اولیه', 'Original deadline')
                    : tr(c, 'تاریخ و ساعت', 'Date and time'),
                dateText(
                  c,
                  selectedDate,
                  year: true,
                  time: kind != Kind.semester,
                ),
                () => dateChoice(withTime: kind != Kind.semester),
              ),
            if (kind == Kind.semester)
              option(
                c,
                tr(c, 'پایان نیم‌سال', 'Semester end'),
                dateText(c, endDate, year: true),
                () => dateChoice(isEnd: true),
              ),
            if ([Kind.session, Kind.exam, Kind.quiz, Kind.event].contains(kind))
              input(c, 'place', tr(c, 'مکان', 'Location')),
            if ([Kind.exam, Kind.quiz].contains(kind))
              input(c, 'topics', tr(c, 'محدوده مطالب', 'Topics'), lines: 2),
            if (kind == Kind.event) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: topicCategory,
                  decoration: InputDecoration(
                    labelText: tr(c, 'دسته‌بندی', 'Category'),
                  ),
                  items: [
                    for (final key in categories)
                      DropdownMenuItem(
                        value: key,
                        child: Text(category(c, key)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) _updateView(() => topicCategory = value);
                  },
                ),
              ),
              if (image != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      image,
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: selectPhoto,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(tr(c, 'انتخاب پوستر', 'Choose poster')),
                  ),
                  if (image != null)
                    IconButton(
                      onPressed: () => _updateView(() => photo = ''),
                      icon: const FigcraftIcon(CampusGlyph.close),
                      tooltip: tr(c, 'حذف پوستر', 'Remove poster'),
                    ),
                ],
              ),
            ],
            if (kind != Kind.semester &&
                kind != Kind.course &&
                kind != Kind.session)
              input(
                c,
                'description',
                tr(c, 'توضیحات', 'Description'),
                lines: 3,
              ),
            if (kind == Kind.assignment || kind == Kind.phase)
              input(
                c,
                'checklist',
                tr(
                  c,
                  'چک‌لیست (هر مورد در یک خط)',
                  'Checklist (one item per line)',
                ),
                lines: 3,
              ),
            if (isActivity(kind))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<int>(
                  initialValue: reminder,
                  decoration: InputDecoration(
                    labelText: tr(c, 'یادآور', 'Reminder'),
                  ),
                  items: [
                    for (final value in reminderValues)
                      DropdownMenuItem(
                        value: value,
                        child: Label(reminderName(c, value)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) _updateView(() => reminder = value);
                  },
                ),
              ),
            FilledButton(
              onPressed: busy ? null : () => save(store),
              child: Text(tr(c, 'ذخیره', 'Save')),
            ),
          ],
        ),
      ),
    );
  }
}
