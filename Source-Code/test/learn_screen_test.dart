import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clockwise_kids/app.dart';
import 'package:clockwise_kids/state/clockwise_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('learn screen toggles explore/set mode and minute helpers', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = ClockWiseController();
    await c.load();

    await tester.pumpWidget(ChangeNotifierProvider.value(value: c, child: const ClockWiseApp()));
    await tester.pumpAndSettle();

    expect(find.text('Drag the hands to explore time'), findsOneWidget);
    await tester.tap(find.text('Set the Clock'));
    await tester.pumpAndSettle();
    expect(find.text('Set the clock to'), findsOneWidget);
    expect(find.text('Check Time'), findsOneWidget);

    final minuteHelpers = find.text('Minute numbers');
    expect(minuteHelpers, findsOneWidget);
    await tester.ensureVisible(minuteHelpers);
    await tester.pumpAndSettle();
    await tester.tap(minuteHelpers);
    await tester.pumpAndSettle();
    expect(c.settings.showMinuteHelpers, isFalse);
  });
}
