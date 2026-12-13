import 'package:habit_spark/app.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsController = await SettingsController.create();
  runApp(HabitSparkApp(settingsController: settingsController));
}
