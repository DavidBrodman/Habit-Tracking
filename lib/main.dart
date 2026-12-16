import 'package:habit_spark/app.dart';
import 'package:habit_spark/core/notifications/notification_service.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsController = await SettingsController.create();
  final notificationService = LocalNotificationService();
  await notificationService.initialize();

  runApp(
    HabitSparkApp(
      settingsController: settingsController,
      notificationService: notificationService,
    ),
  );
}
