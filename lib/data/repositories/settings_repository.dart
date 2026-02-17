import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/app_setting.dart';

class SettingsRepository {
  SettingsRepository({AppDatabase? database}) : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<void> setSetting(AppSetting setting) async {
    final Database db = await _database.database;
    await db.insert(
      'settings',
      setting.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AppSetting?> getSetting(String key) async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppSetting.fromMap(rows.first);
  }

  Future<List<AppSetting>> getAllSettings() async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query('settings');
    return rows.map(AppSetting.fromMap).toList(growable: false);
  }
}
