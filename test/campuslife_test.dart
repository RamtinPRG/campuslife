import 'package:campuslife/data/database.dart';
import 'package:campuslife/data/models.dart';
import 'package:campuslife/data/store.dart';
import 'package:campuslife/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CampusDatabase db;
  late CampusStore store;

  setUp(() async {
    db = CampusDatabase(NativeDatabase.memory());
    store = await CampusStore.open(database: db);
  });
  tearDown(() => db.close());

  test(
    'deadline extensions preserve original dates and completion takes priority',
    () async {
      final item = store.find('avl')!;
      final due = item.due!;
      expect(item.extensions, hasLength(1));
      expect(due.isAfter(item.date('date')!), isTrue);
      expect(item.status(due.subtract(const Duration(hours: 1))), 'extended');
      expect(item.status(due.add(const Duration(minutes: 1))), 'overdue');
      final completed = item.update(values: {'done': true});
      await store.put(completed);
      expect(
        store.find(item.id)!.status(due.add(const Duration(days: 1))),
        'completed',
      );
      final reloaded = await CampusStore.open(database: db);
      expect(reloaded.find(item.id)!.date('date'), item.date('date'));
      expect(reloaded.find(item.id)!.due, due);
      expect(reloaded.find(item.id)!.complete, isTrue);
      reloaded.dispose();
    },
  );

  test('new semester starts empty, backup restores links, deleting course cascades', () async {
    final backup = store.exportData();
    final newSemester = Entry(store.newId(), Kind.semester, 'Next semester');
    await store.startSemester(newSemester);
    expect(store.courses, isEmpty);
    expect(store.find('avl'), isNotNull);
    expect(store.activities.any((e) => e.id == 'avl'), isFalse);
    await store.importData(backup);
    expect(store.active!.id, 'current');
    expect(store.courseOf(store.find('phase1')!)!.id, 'ds');
    await expectLater(
      store.importData(
        backup.replaceFirst('"parent": "dsProject"', '"parent": "missing"'),
      ),
      throwsFormatException,
    );
    expect(store.find('phase1'), isNotNull);
    await store.remove(store.find('ds')!);
    expect(store.find('phase1'), isNull);
    final reloaded = await CampusStore.open(database: db);
    expect(reloaded.find('avl'), isNull);
    expect(reloaded.find('os'), isNotNull);
    reloaded.dispose();
  });

  Future<void> buildApp(
    WidgetTester tester, {
    bool english = false,
    bool dark = false,
    Size size = const Size(412, 892),
  }) async {
    await tester.runAsync(
      () => store.set({
        'onboarded': true,
        'language': english ? 'en' : 'fa',
        'theme': dark ? 'dark' : 'light',
      }),
    );
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [campusProvider.overrideWith((ref) => store)],
        child: const CampusLife(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Persian dashboard, course detail, timetable and calendar navigate in RTL',
    (tester) async {
      await buildApp(tester);
      final greeting = find.text('سلام، حسین احمدی');
      expect(greeting, findsOneWidget);
      expect(Directionality.of(tester.element(greeting)), TextDirection.rtl);
      await tester.tap(find.text('دروس'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ساختمان داده‌ها').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('درخت جستجو و AVL'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNWidgets(3));
      await tester.tap(find.byTooltip('بازگشت'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('برنامه'));
      await tester.pumpAndSettle();
      expect(find.text('برنامه هفتگی'), findsOneWidget);
      await tester.tap(find.text('تقویم'));
      await tester.pumpAndSettle();
      expect(find.text('تقویم دانشگاهی'), findsOneWidget);
      await tester.tap(find.text('هفتگی'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Dark English layout works on a narrow phone', (tester) async {
    await buildApp(
      tester,
      english: true,
      dark: true,
      size: const Size(320, 640),
    );
    final greeting = find.text('Hello, Hossein Ahmadi');
    expect(greeting, findsOneWidget);
    expect(Directionality.of(tester.element(greeting)), TextDirection.ltr);
    expect(Theme.of(tester.element(greeting)).brightness, Brightness.dark);
    for (final label in [
      'Schedule',
      'Courses',
      'Calendar',
      'Profile',
      'Home',
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Overflow in $label');
    }
  });

  testWidgets('A new event persists and appears on the events screen', (
    tester,
  ) async {
    await buildApp(tester, english: true);
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Events'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add event'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Study group');
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.scrollUntilVisible(
      save,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.runAsync(() async {
      await tester.tap(save);
      for (
        var i = 0;
        i < 25 && !store.activities.any((e) => e.title == 'Study group');
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    expect(store.activities.any((e) => e.title == 'Study group'), isTrue);
    expect(find.text('Study group'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
