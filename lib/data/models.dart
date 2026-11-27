enum Kind {
  semester,
  course,
  session,
  assignment,
  project,
  phase,
  exam,
  quiz,
  event,
}

typedef Json = Map<String, dynamic>;

class Entry {
  const Entry(
    this.id,
    this.kind,
    this.title, {
    this.parent,
    this.values = const {},
  });

  factory Entry.fromJson(Json json) => Entry(
    json['id'] as String,
    Kind.values.byName(json['kind'] as String),
    json['title'] as String,
    parent: json['parent'] as String?,
    values: Map<String, dynamic>.from(json['values'] as Map),
  );

  final String id;
  final Kind kind;
  final String title;
  final String? parent;
  final Json values;

  Json toJson() => {
    'id': id,
    'kind': kind.name,
    'title': title,
    'parent': parent,
    'values': values,
  };
  String get english => value('en', title);
  String localized(bool fa) => fa ? title : english;
  String value(String key, [String fallback = '']) =>
      values[key] as String? ?? fallback;
  int number(String key, [int fallback = 0]) => values[key] as int? ?? fallback;
  bool flag(String key) => values[key] == true;
  DateTime? date(String key) => DateTime.tryParse(value(key))?.toLocal();
  DateTime? get due => extensions.isEmpty
      ? date('date')
      : DateTime.parse(extensions.last['date'] as String).toLocal();
  List<Json> get extensions => records('extensions');
  List<Json> get checklist => records('checklist');
  List<Json> records(String key) =>
      (values[key] as List?)
          ?.map((item) => Map<String, dynamic>.from(item as Map))
          .toList() ??
      [];
  int get checked => checklist.where((item) => item['done'] == true).length;
  bool get complete =>
      flag('done') || (checklist.isNotEmpty && checked == checklist.length);
  double get progress => complete
      ? 1
      : checklist.isEmpty
      ? 0
      : checked / checklist.length;

  String status(DateTime now) {
    if (complete) return 'completed';
    if (due?.isBefore(now) ?? false) return 'overdue';
    if (extensions.isNotEmpty) return 'extended';
    return checked > 0 || flag('prepared') ? 'inProgress' : 'notStarted';
  }

  Entry update({String? title, String? parent, Json values = const {}}) =>
      Entry(
        id,
        kind,
        title ?? this.title,
        parent: parent ?? this.parent,
        values: {...this.values, ...values},
      );
}

DateTime dayOnly(DateTime day) => DateTime(day.year, day.month, day.day);
DateTime shiftDay(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);
int weekdayIndex(DateTime date) => (date.weekday + 1) % 7;
bool sameDay(DateTime first, DateTime second) =>
    dayOnly(first) == dayOnly(second);
bool isActivity(Kind kind) => switch (kind) {
  Kind.assignment || Kind.phase || Kind.exam || Kind.quiz || Kind.event => true,
  _ => false,
};
