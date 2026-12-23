import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'state/clockwise_controller.dart';

class ClockWiseApp extends StatelessWidget {
  const ClockWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ClockWiseController>();
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: controller.themeMode,
      home: const MainShell(),
    );
  }
}
