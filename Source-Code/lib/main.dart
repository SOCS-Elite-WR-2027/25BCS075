import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/clockwise_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = ClockWiseController();
  await controller.load();
  runApp(
    ChangeNotifierProvider<ClockWiseController>.value(
      value: controller,
      child: const ClockWiseApp(),
    ),
  );
}
