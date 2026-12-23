import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clockwise_kids/app.dart';
import 'package:clockwise_kids/state/clockwise_controller.dart';

Widget buildTestApp(ClockWiseController controller) {
  return ChangeNotifierProvider<ClockWiseController>.value(
    value: controller,
    child: const ClockWiseApp(),
  );
}

Future<ClockWiseController> makeController() async {
  SharedPreferences.setMockInitialValues({});
  final c = ClockWiseController();
  await c.load();
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('navigation switches tabs and shows parent gate', (tester) async {
    final c = await makeController();
    await tester.pumpWidget(buildTestApp(c));
    await tester.pumpAndSettle();

    expect(find.text('Learn the Clock'), findsWidgets);
    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Routines'), findsWidgets);

    await tester.tap(find.text('Challenge'));
    await tester.pumpAndSettle();
    expect(find.text('Time Challenge'), findsWidgets);

    await tester.tap(find.text('Parents'));
    await tester.pumpAndSettle();
    expect(find.text('Grown-Ups Only'), findsOneWidget);
  });
}
