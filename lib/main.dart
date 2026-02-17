import 'package:flutter/material.dart';

import 'app/fitnesstracker_app.dart';
import 'domain/services/background_task_service.dart';
import 'domain/services/daily_reset_service.dart';
import 'domain/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackgroundTaskService.initialize();
  await NotificationService.instance.initialize();
  await DailyResetService().ensureTodayEntry();
  runApp(const FitnessTrackerApp());
}
