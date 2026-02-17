import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/step_entry.dart';

class StepsRepository {
  StepsRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<StepEntry?> fetchByDate(String date) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'steps',
      where: 'date = ?',
      whereArgs: [date],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return StepEntry.fromMap(rows.first);
  }

  Future<List<StepEntry>> fetchRange(String startDate, String endDate) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'steps',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC',
    );
    return rows.map(StepEntry.fromMap).toList(growable: false);
  }

  Future<List<StepEntry>> fetchAll() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'steps',
      orderBy: 'date ASC',
    );
    return rows.map(StepEntry.fromMap).toList(growable: false);
  }

  Future<StepEntry> upsertForDate(StepEntry entry) async {
    final StepEntry? existing = await fetchByDate(entry.date);
    final Database db = await _database.database;

    if (existing == null) {
      final int id = await db.insert(
        'steps',
        entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return entry.copyWith(id: id);
    }

    await db.update(
      'steps',
      entry.copyWith(id: existing.id).toMap(),
      where: 'id = ?',
      whereArgs: [existing.id],
    );
    return entry.copyWith(id: existing.id);
  }

  Future<int> deleteById(int id) async {
    final Database db = await _database.database;
    return db.delete('steps', where: 'id = ?', whereArgs: [id]);
  }
}
