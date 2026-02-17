import 'dart:async';

import 'package:pedometer/pedometer.dart';

import '../../core/constants/setting_keys.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/app_setting.dart';
import '../../data/models/step_entry.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/steps_repository.dart';
import 'achievements_service.dart';
import 'notification_service.dart';

class StepCounterService {
  StepCounterService({SettingsRepository? settings, StepsRepository? steps})
      : _settings = settings ?? SettingsRepository(),
        _steps = steps ?? StepsRepository();

  final SettingsRepository _settings;
  final StepsRepository _steps;

  StreamSubscription<StepCount>? _subscription;
  final StreamController<StepEntry> _controller = StreamController.broadcast();

  Stream<StepEntry> get stream => _controller.stream;

  Future<void> start() async {
    _subscription ??= Pedometer.stepCountStream.listen(_onStepCount, onError: _onError);
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _onStepCount(StepCount event) async {
    final String today = formatDateKey(event.timeStamp);
    final AppSetting? baselineCountSetting = await _settings.getSetting(settingKeyBaselineCount);
    final AppSetting? baselineDateSetting = await _settings.getSetting(settingKeyBaselineDate);

    int baseline = int.tryParse(baselineCountSetting?.value ?? '') ?? event.steps;

    if (baselineDateSetting?.value != today) {
      baseline = event.steps;
      await _settings.setSetting(AppSetting(key: settingKeyBaselineDate, value: today));
      await _settings.setSetting(AppSetting(key: settingKeyBaselineCount, value: '$baseline'));
    }

    int dailySteps = event.steps - baseline;
    if (dailySteps < 0) {
      baseline = event.steps;
      dailySteps = 0;
      await _settings.setSetting(AppSetting(key: settingKeyBaselineCount, value: '$baseline'));
    }

    final StepEntry entry = StepEntry(date: today, count: dailySteps);
    final StepEntry stored = await _steps.upsertForDate(entry);
    _controller.add(stored);
    await _maybeNotifyMilestone(stored);
    await _maybeEvaluateAchievements(stored);
  }

  void _onError(Object error) {
    _controller.addError(error);
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }

  Future<void> _maybeNotifyMilestone(StepEntry entry) async {
    final int goal = entry.goal == 0 ? 10000 : entry.goal;
    final double progress = entry.count / goal;
    int milestone = 0;

    if (progress >= 1) {
      milestone = 100;
    } else if (progress >= 0.75) {
      milestone = 75;
    } else if (progress >= 0.5) {
      milestone = 50;
    }

    if (milestone == 0) return;

    final String key = '$settingKeyGoalMilestonePrefix${entry.date}';
    final AppSetting? lastSetting = await _settings.getSetting(key);
    final int last = int.tryParse(lastSetting?.value ?? '') ?? 0;

    if (milestone <= last) return;

    await _settings.setSetting(AppSetting(key: key, value: '$milestone'));
    await NotificationService.instance.showGoalMilestone(milestone, entry.count, goal);
  }

  Future<void> _maybeEvaluateAchievements(StepEntry entry) async {
    const int stepThreshold = 250;
    final String key = '$settingKeyAchievementCheckPrefix${entry.date}';
    final AppSetting? lastSetting = await _settings.getSetting(key);
    final int lastCount = int.tryParse(lastSetting?.value ?? '') ?? 0;

    if (entry.count - lastCount < stepThreshold) return;

    await _settings.setSetting(AppSetting(key: key, value: '${entry.count}'));
    await AchievementsService().evaluate();
  }
}
