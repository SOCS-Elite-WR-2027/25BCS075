import 'dart:math';

import '../models/routine_item.dart';
import '../models/time_value.dart';
import 'seed_routines.dart';

enum RoutineQuestionMode { matchClock, setClock }

class RoutineRoundQuestion {
  final RoutineItem routine;
  final RoutineQuestionMode mode;
  final List<TimeValue> options; // for matchClock
  final TimeValue? selected;
  final bool? correct;

  const RoutineRoundQuestion({
    required this.routine,
    required this.mode,
    this.options = const [],
    this.selected,
    this.correct,
  });

  RoutineRoundQuestion copyWith({TimeValue? selected, bool? correct}) {
    return RoutineRoundQuestion(
      routine: routine,
      mode: mode,
      options: options,
      selected: selected ?? this.selected,
      correct: correct ?? this.correct,
    );
  }
}

class RoutineGameEngine {
  final Random _random;
  RoutineGameEngine({Random? random}) : _random = random ?? Random();

  List<RoutineRoundQuestion> buildRound({
    DayPeriod? period,
    int count = 5,
    RoutineQuestionMode mode = RoutineQuestionMode.matchClock,
  }) {
    final pool = List<RoutineItem>.from(SeedRoutines.byPeriod(period))..shuffle(_random);
    final selected = pool.take(count.clamp(1, pool.length)).toList();
    return selected.map((routine) {
      final options = mode == RoutineQuestionMode.matchClock ? _buildOptions(routine.targetTime) : <TimeValue>[];
      return RoutineRoundQuestion(routine: routine, mode: mode, options: options);
    }).toList();
  }

  List<TimeValue> _buildOptions(TimeValue correct) {
    final set = <String>{_key(correct)};
    final options = <TimeValue>[correct];
    while (options.length < 4) {
      final hour = _random.nextInt(12);
      final minute = [0, 15, 30, 45][_random.nextInt(4)];
      final candidate = TimeValue(hour: hour, minute: minute);
      final key = _key(candidate);
      if (set.add(key)) options.add(candidate);
    }
    options.shuffle(_random);
    return options;
  }

  String _key(TimeValue t) => '${t.hour % 12}:${t.minute}';

  bool isCorrect(RoutineItem item, TimeValue answer) {
    return item.targetTime.hour % 12 == answer.hour % 12 && item.targetTime.minute == answer.minute;
  }
}
