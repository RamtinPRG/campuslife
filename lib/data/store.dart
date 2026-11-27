import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:path_provider/path_provider.dart';

import 'database.dart';
import 'models.dart';
import 'platform.dart';
import 'seed.dart';

final campusProvider = ChangeNotifierProvider<CampusStore>((ref) {
  throw StateError('CampusStore must be provided at startup.');
});

class CampusStore extends ChangeNotifier {
  CampusStore._(this.database, this._entries, this._settings);
  final CampusDatabase database;
  List<Entry> _entries;
  Json _settings;
  Future<void> _pending = Future.value();
  int _sequence = 0;
  bool reminderFailure = false;

  static Future<CampusStore> open({
    CampusDatabase? database,
    DateTime? now,
  }) async {
    final db =
        database ??
        CampusDatabase(
          NativeDatabase.createInBackground(
            File(
              '${(await getApplicationSupportDirectory()).path}/campuslife.sqlite',
            ),
          ),
        );
    final previous = await db.readState();
    if (previous != null) {
      return CampusStore._(db, previous.entries, {
        ...defaultSettings,
        ...previous.settings,
      });
    }
    final store = CampusStore._(db, sampleData(now ?? DateTime.now()), {
      ...defaultSettings,
    });
    await db.save(store._entries, store._settings);
    return store;
  }

  bool get fa => setting<String>('language') == 'fa';
  T setting<T>(String key) => _settings[key] as T;
  String get exportProfileImage => _settings['avatar'] as String? ?? '';
  DateTime? get lastBackup =>
      DateTime.tryParse(_settings['lastBackup'] as String? ?? '')?.toLocal();
  List<Entry> get entries => List.unmodifiable(_entries);
  Entry? find(String? id) => _entries.where((row) => row.id == id).firstOrNull;
  Entry? get active => find(setting<String>('active'));
  List<Entry> children(String? id, [Kind? kind]) => _entries
      .where((row) => row.parent == id && (kind == null || row.kind == kind))
      .toList();
  List<Entry> get courses =>
      active == null ? [] : children(active!.id, Kind.course);
  String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

  Entry? courseOf(Entry row) {
    Entry? item = row;
    while (item != null && item.kind != Kind.course) {
      item = find(item.parent);
    }
    return item;
  }

  bool isActive(Entry row) =>
      row.kind == Kind.event ||
      (active != null && courseOf(row)?.parent == active!.id);
  List<Entry> get activities {
    final result = _entries
        .where((e) => isActivity(e.kind) && isActive(e))
        .toList();
    result.sort(
      (a, b) => (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999)),
    );
    return result;
  }

  List<Entry> sessionsOn(DateTime day) {
    final result = _entries
        .where(
          (e) =>
              e.kind == Kind.session &&
              isActive(e) &&
              (e.flag('repeat')
                  ? e.number('day') == weekdayIndex(day)
                  : e.date('date') != null && sameDay(e.date('date')!, day)),
        )
        .toList();
    result.sort((a, b) => a.number('start').compareTo(b.number('start')));
    return result;
  }

  bool conflicts(Entry a, Entry b) {
    if (a.id == b.id ||
        a.kind != Kind.session ||
        b.kind != Kind.session ||
        a.number('day') != b.number('day') ||
        a.number('start') >= b.number('end') ||
        b.number('start') >= a.number('end')) {
      return false;
    }
    return a.flag('repeat') ||
        b.flag('repeat') ||
        (a.date('date') != null &&
            b.date('date') != null &&
            sameDay(a.date('date')!, b.date('date')!));
  }

  Future<void> put(Entry item) => _change((entries, settings) {
    final at = entries.indexWhere((e) => e.id == item.id);
    if (at < 0) {
      entries.add(item);
    } else {
      entries[at] = item;
    }
  });

  Future<void> update(String id, Entry Function(Entry) edit) =>
      _change((entries, _) {
        final index = entries.indexWhere((row) => row.id == id);
        if (index < 0) throw StateError('The entry was deleted');
        entries[index] = edit(entries[index]);
      });

  Future<void> remove(Entry item) => _change((entries, settings) {
    final ids = {item.id};
    bool added;
    do {
      final length = ids.length;
      ids.addAll(entries.where((e) => ids.contains(e.parent)).map((e) => e.id));
      added = ids.length != length;
    } while (added);
    entries.removeWhere((e) => ids.contains(e.id));
  });

  Future<void> set(Json changes) =>
      _change((_, settings) => settings.addAll(changes));
  Future<void> startSemester(Entry term) => _change((entries, settings) {
    entries.add(term);
    settings['active'] = term.id;
  });

  String exportData() => const JsonEncoder.withIndent('  ').convert({
    'app': 'CampusLife',
    'version': 1,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'entries': _entries.map((e) => e.toJson()).toList(),
    'settings': _settings,
  });

  Future<void> importData(String raw) async {
    final root = jsonDecode(raw) as Json;
    if (root['version'] != 1) {
      throw const FormatException('Unsupported backup version');
    }
    final rows = (root['entries'] as List)
        .map((e) => Entry.fromJson(e as Json))
        .toList();
    final byId = {for (final row in rows) row.id: row};
    if (byId.length != rows.length) {
      throw const FormatException('Duplicate IDs');
    }
    for (final row in rows) {
      final expected = switch (row.kind) {
        Kind.semester || Kind.event => null,
        Kind.course => Kind.semester,
        Kind.phase => Kind.project,
        _ => Kind.course,
      };
      if ((expected == null && row.parent != null) ||
          (expected != null && byId[row.parent]?.kind != expected) ||
          row.title.trim().isEmpty) {
        throw const FormatException('Invalid entry');
      }
      final due = row.due;
      if (isActivity(row.kind) && due == null) {
        throw const FormatException('Missing date');
      }
      if (row.kind == Kind.session) {
        if (row.number('day') < 0 ||
            row.number('day') > 6 ||
            row.number('end') <= row.number('start')) {
          throw const FormatException('Invalid session');
        }
      }
      final values = row.values;
      if (const [
            'color',
            'credits',
            'reminder',
          ].any((key) => values[key] != null && values[key] is! int) ||
          const [
            'en',
            'code',
            'place',
            'placeEn',
            'instructor',
            'instructorEn',
            'description',
            'descriptionEn',
            'topic',
            'topicEn',
            'topics',
            'topicsEn',
            'photo',
            'category',
            'created',
            'date',
            'endDate',
          ].any((key) => values[key] != null && values[key] is! String) ||
          row.checklist.any(
            (item) =>
                item['title'] is! String ||
                (item['en'] != null && item['en'] is! String) ||
                item['done'] is! bool,
          )) {
        throw const FormatException('Invalid entry attributes');
      }
      if (row.kind == Kind.event &&
          !const [
            'personal',
            'sport',
            'seminar',
            'workshop',
            'culture',
          ].contains(row.value('category', 'personal'))) {
        throw const FormatException('Invalid event category');
      }
      for (final item in row.extensions) {
        if (item['date'] is! String ||
            DateTime.tryParse(item['date'] as String) == null ||
            (item['reason'] != null && item['reason'] is! String)) {
          throw const FormatException('Invalid deadline extension');
        }
      }
    }
    final preferences = {...defaultSettings, ...root['settings'] as Json};
    for (final key in defaultSettings.keys) {
      if (preferences[key].runtimeType != defaultSettings[key].runtimeType) {
        throw const FormatException('Invalid setting');
      }
    }
    if (!const ['fa', 'en'].contains(preferences['language']) ||
        !const ['light', 'dark', 'system'].contains(preferences['theme']) ||
        (preferences['weekStart'] as int) < 0 ||
        (preferences['weekStart'] as int) > 6 ||
        !const [0, 15, 30, 60, 120, 1440].contains(preferences['reminder']) ||
        (preferences['avatar'] != null && preferences['avatar'] is! String) ||
        (preferences['lastBackup'] != null &&
            preferences['lastBackup'] is! String)) {
      throw const FormatException('Invalid app preferences');
    }
    final active = preferences['active'] as String;
    if (active.isNotEmpty && byId[active]?.kind != Kind.semester) {
      throw const FormatException('Invalid active term');
    }
    preferences['onboarded'] = true;
    await _change((entries, settings) {
      entries
        ..clear()
        ..addAll(rows);
      settings
        ..clear()
        ..addAll(preferences);
    });
  }

  Future<void> _change(void Function(List<Entry>, Json) mutate) {
    final operation = _pending.then((_) async {
      final entries = [..._entries];
      final settings = {..._settings};
      mutate(entries, settings);
      await database.save(entries, settings);
      _entries = entries;
      _settings = settings;
      notifyListeners();
      await syncReminders();
    });
    _pending = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return operation;
  }

  Future<void> syncReminders() async {
    final now = DateTime.now();
    final reminders = <Json>[];
    if (setting<bool>('alerts')) {
      for (final item in activities) {
        final lead = item.number('reminder', setting<int>('reminder'));
        if (lead < 0 || item.complete || item.due == null) continue;
        final trigger = item.due!.subtract(Duration(minutes: lead));
        if (trigger.isAfter(now)) {
          reminders.add({
            'id': item.id,
            'when': trigger.millisecondsSinceEpoch,
            'title': item.localized(fa),
            'body': fa ? 'یادآوری کمپس‌لایف' : 'CampusLife reminder',
          });
        }
      }
    }
    final success = await CampusPlatform.sync(reminders);
    if (reminderFailure == success) {
      reminderFailure = !success;
      notifyListeners();
    }
  }
}
