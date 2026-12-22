import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clockwise_kids/app.dart';
import 'package:clockwise_kids/state/clockwise_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('challenge screen shows explanation and advances progress', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = ClockWiseController();
    await c.load();

    await tester.pumpWidget(ChangeNotifierProvider.value(value: c, child: const ClockWiseApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Challenge'));
    await tester.pumpAndSettle();

    expect(find.text('Time Challenge'), findsWidgets);
    expect(find.textContaining('Question 1 of 5'), findsOneWidget);

    // Tap the first answer button.
    final answerButtons = find.byType(FilledButton);
    expect(answerButtons, findsWidgets);
    await tester.tap(answerButtons.first);
    await tester.pumpAndSettle();

    expect(find.text('Show Me Why'), findsOneWidget);
    await tester.tap(find.text('Show Me Why'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Start at'), findsWidgets);

    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 2 of 5'), findsOneWidget);
  });
}
