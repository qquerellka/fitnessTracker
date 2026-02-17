import 'package:workmanager/workmanager.dart';

import 'daily_reset_service.dart';

const String taskNameDailyMaintenance = 'daily_maintenance';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case taskNameDailyMaintenance:
        await DailyResetService().ensureTodayEntry();
        break;
      default:
        break;
    }
    return Future.value(true);
  });
}

class BackgroundTaskService {
  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    await Workmanager().registerPeriodicTask(
      taskNameDailyMaintenance,
      taskNameDailyMaintenance,
      frequency: const Duration(hours: 1),
    );
  }
}
