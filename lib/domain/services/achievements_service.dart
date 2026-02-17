import '../../core/utils/date_utils.dart';
import '../../data/models/achievement.dart';
import '../../data/repositories/achievements_repository.dart';
import '../../data/repositories/steps_repository.dart';

class AchievementsService {
  AchievementsService({AchievementsRepository? achievements, StepsRepository? steps})
      : _achievements = achievements ?? AchievementsRepository(),
        _steps = steps ?? StepsRepository();

  final AchievementsRepository _achievements;
  final StepsRepository _steps;

  Future<List<Achievement>> evaluate() async {
    final List<Achievement> existing = await _achievements.fetchAll();
    final Set<String> unlocked = existing.map((a) => a.name).toSet();
    final List<Achievement> newlyUnlocked = [];

    final List<StepEntryWithDate> stepEntries = await _loadStepEntries();
    final int totalSteps = stepEntries.fold(0, (sum, entry) => sum + entry.count);

    final int streak = _currentStreak(stepEntries);

    final List<_AchievementRule> rules = [
      _AchievementRule('10,000 steps (Beginner)', totalSteps >= 10000),
      _AchievementRule('50,000 steps (Enthusiast)', totalSteps >= 50000),
      _AchievementRule('100,000 steps (Pro)', totalSteps >= 100000),
      _AchievementRule('7-day streak (Fire)', streak >= 7),
      _AchievementRule('30-day streak (Unstoppable)', streak >= 30),
      _AchievementRule('100-day streak (Legend)', streak >= 100),
    ];

    final String today = formatDateKey(DateTime.now());

    for (final _AchievementRule rule in rules) {
      if (!rule.unlocked || unlocked.contains(rule.name)) {
        continue;
      }
      final Achievement achievement = Achievement(
        name: rule.name,
        unlockedDate: today,
        icon: null,
      );
      await _achievements.insert(achievement);
      newlyUnlocked.add(achievement);
    }

    return newlyUnlocked;
  }

  Future<List<StepEntryWithDate>> _loadStepEntries() async {
    final entries = await _steps.fetchAll();
    return entries
        .map((entry) => StepEntryWithDate(entry.date, entry.count))
        .where((entry) => entry.count > 0)
        .toList(growable: false);
  }

  int _currentStreak(List<StepEntryWithDate> entries) {
    return currentStreakFromDates(entries.map((entry) => entry.date).toList());
  }

  static int currentStreakFromDates(List<String> dates) {
    if (dates.isEmpty) return 0;

    dates.sort();
    int current = 1;

    for (int i = dates.length - 1; i > 0; i--) {
      final DateTime currentDate = DateTime.parse(dates[i]);
      final DateTime prev = DateTime.parse(dates[i - 1]);
      final Duration diff = currentDate.difference(prev);

      if (diff.inDays == 1) {
        current += 1;
      } else {
        break;
      }
    }

    return current;
  }
}

class StepEntryWithDate {
  StepEntryWithDate(this.date, this.count);

  final String date;
  final int count;
}

class _AchievementRule {
  const _AchievementRule(this.name, this.unlocked);

  final String name;
  final bool unlocked;
}
