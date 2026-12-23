import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clockwise_kids/app.dart';
import 'package:clockwise_kids/state/clockwise_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parent gate unlocks dashboard and opens settings', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = ClockWiseController();
    await c.load();

    await tester.pumpWidget(ChangeNotifierProvider.value(value: c, child: const ClockWiseApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Parents'));
    await tester.pumpAndSettle();
    expect(find.text('Grown-Ups Only'), findsOneWidget);

    // Read the question and compute answer.
    final questionText = tester.widget<Text>(find.textContaining('What is').first).data!;
    final match = RegExp(r'What is (\d+) × (\d+) \?').firstMatch(questionText);
    expect(match, isNotNull);
    final a = int.parse(match!.group(1)!);
    final b = int.parse(match.group(2)!);
    await tester.enterText(find.byType(TextField).first, '${a * b}');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('Parent Dashboard'), findsOneWidget);
    expect(find.text('Total Questions'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Parent Settings'), findsOneWidget);
  });
}
