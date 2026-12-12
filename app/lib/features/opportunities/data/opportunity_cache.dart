import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import 'models/opportunity.dart';

/// Read-only fallback copy of opportunities, used when the network is down.
/// Does nothing on web.
///
/// Every save inserts a new row, so the row with the highest `rowid` is the
/// latest stored copy of an opportunity.
class OpportunityCache {
  OpportunityCache({DatabaseHelper? db}) : _db = db ?? DatabaseHelper.instance;

  static final OpportunityCache instance = OpportunityCache();

  static const recommendedList = 'recommended';
  static const viewedList = 'viewed';
  static const myPostsList = 'myPosts';

  final DatabaseHelper _db;

  /// Replaces the whole list, keeping the order of [items].
  Future<void> saveList(String list, List<Opportunity> items) async {
    if (kIsWeb) return;
    final database = await _db.database;
    await database.transaction((txn) async {
      await txn.delete('opportunity_cache', where: 'list_name = ?', whereArgs: [list]);
      for (var i = 0; i < items.length; i++) {
        await txn.insert('opportunity_cache', _row(list, items[i], i));
      }
    });
  }

  Future<List<Opportunity>> readList(String list) async {
    if (kIsWeb) return [];
    final database = await _db.database;
    final rows = await database.query(
      'opportunity_cache',
      where: 'list_name = ?',
      whereArgs: [list],
      orderBy: 'position',
    );
    return rows.map(_fromRow).toList();
  }

  /// Adds opportunities to the viewed list; one with the same id is replaced.
  Future<void> saveViewed(List<Opportunity> items) async {
    if (kIsWeb || items.isEmpty) return;
    final database = await _db.database;
    final batch = database.batch();
    for (var i = 0; i < items.length; i++) {
      batch.insert(
        'opportunity_cache',
        _row(viewedList, items[i], i),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<Opportunity?> findById(String id) async {
    if (kIsWeb) return null;
    final database = await _db.database;
    final rows = await database.query(
      'opportunity_cache',
      columns: ['json'],
      where: 'opportunity_id = ?',
      whereArgs: [id],
      orderBy: 'rowid DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  /// Every opportunity once (its latest copy), newest first.
  Future<List<Opportunity>> readAll() async {
    if (kIsWeb) return [];
    final database = await _db.database;
    final rows = await database.rawQuery(
      'SELECT json FROM opportunity_cache '
      'WHERE rowid IN (SELECT MAX(rowid) FROM opportunity_cache GROUP BY opportunity_id) '
      'ORDER BY rowid DESC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<void> clear() async {
    if (kIsWeb) return;
    final database = await _db.database;
    await database.delete('opportunity_cache');
  }

  Map<String, Object?> _row(String list, Opportunity o, int position) => {
        'list_name': list,
        'opportunity_id': o.id,
        'position': position,
        'json': jsonEncode(o.toJson()),
      };

  Opportunity _fromRow(Map<String, Object?> row) =>
      Opportunity.fromJson(jsonDecode(row['json'] as String) as Map<String, dynamic>);
}
