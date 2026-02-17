import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/achievement.dart';

class AchievementsRepository {
  AchievementsRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<int> insert(Achievement achievement) async {
    final Database db = await _database.database;
    return db.insert('achievements', achievement.toMap());
  }

  Future<List<Achievement>> fetchAll() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query('achievements');
    return rows.map(Achievement.fromMap).toList(growable: false);
  }

  Future<int> update(Achievement achievement) async {
    final Database db = await _database.database;
    return db.update(
      'achievements',
      achievement.toMap(),
      where: 'id = ?',
      whereArgs: [achievement.id],
    );
  }
}
