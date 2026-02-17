import '../../core/constants/setting_keys.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/app_setting.dart';
import '../../data/models/step_entry.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/steps_repository.dart';

class DailyResetService {
  DailyResetService({SettingsRepository? settings, StepsRepository? steps})
      : _settings = settings ?? SettingsRepository(),
        _steps = steps ?? StepsRepository();

  final SettingsRepository _settings;
  final StepsRepository _steps;

  Future<void> ensureTodayEntry() async {
    final String today = formatDateKey(DateTime.now());
    final AppSetting? lastDateSetting = await _settings.getSetting(settingKeyLastActiveDate);

    if (lastDateSetting?.value != today) {
      await _steps.upsertForDate(StepEntry(date: today, count: 0));
      await _settings.setSetting(AppSetting(key: settingKeyLastActiveDate, value: today));
    }
  }
}
