import 'package:flutter_test/flutter_test.dart';
import 'package:clockwise_kids/data/routine_game_engine.dart';
import 'package:clockwise_kids/data/seed_routines.dart';
import 'package:clockwise_kids/models/routine_item.dart';
import 'package:clockwise_kids/models/time_value.dart';

void main() {
  group('RoutineGameEngine', () {
    test('builds 5-question round with unique options', () {
      final engine = RoutineGameEngine();
      final round = engine.buildRound(count: 5, mode: RoutineQuestionMode.matchClock);
      expect(round.length, 5);
      for (final q in round) {
        expect(q.options.length, 4);
        final keys = q.options.map((t) => '${t.hour % 12}:${t.minute}').toSet();
        expect(keys.length, 4);
        expect(keys.contains('${q.routine.targetTime.hour % 12}:${q.routine.targetTime.minute}'), true);
      }
    });

    test('filters by period', () {
      final engine = RoutineGameEngine();
      final round = engine.buildRound(period: DayPeriod.morning, count: 10, mode: RoutineQuestionMode.matchClock);
      expect(round.every((q) => q.routine.period == DayPeriod.morning), true);
      expect(round.length, SeedRoutines.byPeriod(DayPeriod.morning).length);
    });

    test('isCorrect compares hour/minute on 12-hour clock', () {
      final engine = RoutineGameEngine();
      final item = SeedRoutines.items.first;
      expect(engine.isCorrect(item, item.targetTime), true);
      expect(engine.isCorrect(item, const TimeValue(hour: 1, minute: 15)), false);
    });
  });
}
