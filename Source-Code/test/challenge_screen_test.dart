import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clockwise_kids/app.dart';
import 'package:clockwise_kids/state/clockwise_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('challenge screen loads and difficulty can be changed', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = ClockWiseController();
    await c.load();

    await tester.pumpWidget(ChangeNotifierProvider.value(value: c, child: const ClockWiseApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Challenge'));
    await tester.pumpAndSettle();

    expect(find.text('Time Challenge'), findsWidgets);
    expect(find.textContaining('Question 1 of 5'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);

    await tester.tap(find.text('Medium'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1 of 5'), findsOneWidget);
  });
}
