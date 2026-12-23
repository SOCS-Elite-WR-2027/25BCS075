import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clockwise_kids/app.dart';
import 'package:clockwise_kids/state/clockwise_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('routine screen loads and can answer a round question', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = ClockWiseController();
    await c.load();

    await tester.pumpWidget(ChangeNotifierProvider.value(value: c, child: const ClockWiseApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Routines'));
    await tester.pumpAndSettle();

    expect(find.text('Daily Routines'), findsWidgets);
    expect(find.textContaining('Question 1 of'), findsOneWidget);

    // Tap first available option card by tapping a digital time text in options area.
    // The prompt area also has no digital time; options do.
    final option = find.textContaining(':').first;
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 950));
    await tester.pumpAndSettle();

    expect(c.totalQuestions, greaterThanOrEqualTo(1));
  });
}
