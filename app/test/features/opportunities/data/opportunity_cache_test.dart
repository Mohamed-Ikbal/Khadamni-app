import 'package:flutter_test/flutter_test.dart';
import 'package:khadamni/core/database/database_helper.dart';
import 'package:khadamni/features/opportunities/data/models/opportunity.dart';
import 'package:khadamni/features/opportunities/data/opportunity_cache.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Opportunity opportunity(String id, String title) => Opportunity(
      id: id,
      title: title,
      company: 'Company',
      organizationType: 'Company',
      location: 'Tunis',
      workMode: 'Remote',
      type: 'Full-time',
      aboutCompany: 'About',
      description: 'Description',
      skills: const ['Dart'],
      contactEmail: 'hr@example.com',
      employerId: 'u1',
    );

void main() {
  late DatabaseHelper db;
  late OpportunityCache cache;

  setUp(() {
    sqfliteFfiInit();
    db = DatabaseHelper(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    cache = OpportunityCache(db: db);
  });

  tearDown(() => db.close());

  test('saveList keeps order and replaces the old list', () async {
    await cache.saveList(OpportunityCache.recommendedList, [
      opportunity('o1', 'One'),
      opportunity('o2', 'Two'),
      opportunity('o3', 'Three'),
    ]);
    var items = await cache.readList(OpportunityCache.recommendedList);
    expect(items.map((o) => o.id), ['o1', 'o2', 'o3']);

    await cache.saveList(OpportunityCache.recommendedList, [
      opportunity('o3', 'Three'),
      opportunity('o4', 'Four'),
    ]);
    items = await cache.readList(OpportunityCache.recommendedList);
    expect(items.map((o) => o.id), ['o3', 'o4']);
  });

  test('lists are separate', () async {
    await cache.saveList(OpportunityCache.recommendedList, [opportunity('o1', 'One')]);
    await cache.saveList(OpportunityCache.myPostsList, [opportunity('o2', 'Two')]);

    expect((await cache.readList(OpportunityCache.recommendedList)).map((o) => o.id), ['o1']);
    expect((await cache.readList(OpportunityCache.myPostsList)).map((o) => o.id), ['o2']);
    expect(await cache.readList(OpportunityCache.viewedList), isEmpty);
  });

  test('saveViewed updates an opportunity with the same id', () async {
    await cache.saveViewed([opportunity('o1', 'Old')]);
    await cache.saveViewed([opportunity('o1', 'New')]);

    final items = await cache.readList(OpportunityCache.viewedList);
    expect(items, hasLength(1));
    expect(items.first.title, 'New');
  });

  test('findById returns the latest copy or null', () async {
    await cache.saveList(OpportunityCache.recommendedList, [opportunity('o1', 'Old')]);
    await cache.saveViewed([opportunity('o1', 'New')]);

    expect((await cache.findById('o1'))?.title, 'New');
    expect(await cache.findById('missing'), isNull);
  });

  test('readAll returns each opportunity once, as its latest stored copy', () async {
    await cache.saveList(OpportunityCache.recommendedList, [opportunity('o1', 'Old')]);
    await cache.saveViewed([opportunity('o1', 'New')]);
    await cache.saveList(OpportunityCache.myPostsList, [opportunity('o2', 'Two')]);

    final all = await cache.readAll();
    expect(all, hasLength(2));
    expect(all.map((o) => o.id), ['o2', 'o1']);
    expect(all.last.title, 'New');

    // The recommended list keeps its own copy.
    final recommended = await cache.readList(OpportunityCache.recommendedList);
    expect(recommended.single.title, 'Old');
  });

  test('clear removes everything', () async {
    await cache.saveList(OpportunityCache.recommendedList, [opportunity('o1', 'One')]);
    await cache.saveViewed([opportunity('o2', 'Two')]);

    await cache.clear();

    expect(await cache.readAll(), isEmpty);
    expect(await cache.readList(OpportunityCache.recommendedList), isEmpty);
    expect(await cache.findById('o1'), isNull);
  });
}
