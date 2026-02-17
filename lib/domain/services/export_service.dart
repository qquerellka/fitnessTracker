import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../data/models/achievement.dart';
import '../../data/models/step_entry.dart';
import '../../data/repositories/achievements_repository.dart';
import '../../data/repositories/steps_repository.dart';

class ExportService {
  ExportService({AchievementsRepository? achievements, StepsRepository? steps})
      : _achievements = achievements ?? AchievementsRepository(),
        _steps = steps ?? StepsRepository();

  final AchievementsRepository _achievements;
  final StepsRepository _steps;

  Future<File> exportStepsToCsv() async {
    final List<StepEntry> entries = await _steps.fetchAll();
    final StringBuffer buffer = StringBuffer('date,count,goal,sync_status\n');

    for (final entry in entries) {
      buffer.writeln('${entry.date},${entry.count},${entry.goal},${entry.syncStatus ? 1 : 0}');
    }

    return _writeFile('steps_export', 'csv', buffer.toString());
  }

  Future<File> exportAllToJson() async {
    final List<StepEntry> steps = await _steps.fetchAll();
    final List<Achievement> achievements = await _achievements.fetchAll();

    final Map<String, Object?> payload = {
      'steps': steps.map((entry) => entry.toMap()).toList(growable: false),
      'achievements': achievements.map((entry) => entry.toMap()).toList(growable: false),
    };

    return _writeFile('fitnesstracker_export', 'json', jsonEncode(payload));
  }

  Future<File> _writeFile(String prefix, String extension, String content) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final File file = File('${directory.path}/$prefix-$timestamp.$extension');
    return file.writeAsString(content);
  }
}
