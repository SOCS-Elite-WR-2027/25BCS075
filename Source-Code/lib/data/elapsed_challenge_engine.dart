import 'dart:math';

import '../models/elapsed_question.dart';
import '../models/time_value.dart';

class ElapsedChallengeEngine {
  final Random _random;
  ElapsedChallengeEngine({Random? random}) : _random = random ?? Random();

  List<ElapsedQuestion> buildRound({required String difficulty, int count = 5}) {
    return List.generate(count, (i) => _makeQuestion(difficulty: difficulty, index: i));
  }

  ElapsedQuestion _makeQuestion({required String difficulty, required int index}) {
    switch (difficulty) {
      case 'medium':
        return _medium(index);
      case 'hard':
        return _hard(index);
      case 'easy':
      default:
        return _easy(index);
    }
  }

  ElapsedQuestion _easy(int index) {
    final startHour = _random.nextInt(12);
    final startMinute = _random.nextBool() ? 0 : 30;
    final start = TimeValue(hour: startHour, minute: startMinute);
    final deltas = [30, 60, -30];
    final delta = deltas[_random.nextInt(deltas.length)];
    final direction = delta >= 0 ? ElapsedDirection.forward : ElapsedDirection.backward;
    final actualDelta = delta.abs();
    final end = direction == ElapsedDirection.forward ? start.addMinutes(actualDelta) : start.addMinutes(-actualDelta);
    final prompt = direction == ElapsedDirection.forward
        ? 'Start at ${start.format12h()}. What time is it after ${_durationText(actualDelta)}?'
        : 'Start at ${start.format12h()}. What time was it ${_durationText(actualDelta)} earlier?';
    final correct = end.format12h();
    final options = _timeOptions(correct, end, step: 30);
    final explanation = direction == ElapsedDirection.forward
        ? 'Start at ${start.format12h()}. Count forward ${_durationText(actualDelta)} to get ${end.format12h()}.'
        : 'Start at ${start.format12h()}. Count back ${_durationText(actualDelta)} to get ${end.format12h()}.';
    return ElapsedQuestion(
      id: 'e-$difficultyish-$index-${start.totalMinutes}-$delta',
      startTime: start,
      deltaMinutes: actualDelta,
      direction: direction,
      questionType: ElapsedQuestionType.endTime,
      prompt: prompt,
      options: options,
      correctAnswer: correct,
      explanation: explanation,
      difficulty: 'easy',
    );
  }

  ElapsedQuestion _medium(int index) {
    final startHour = _random.nextInt(12);
    final startMinute = [0, 15, 30, 45][_random.nextInt(4)];
    final start = TimeValue(hour: startHour, minute: startMinute);
    final deltas = [15, 45, 90];
    final delta = deltas[_random.nextInt(deltas.length)];
    final forward = _random.nextBool();
    final direction = forward ? ElapsedDirection.forward : ElapsedDirection.backward;
    final end = forward ? start.addMinutes(delta) : start.addMinutes(-delta);
    final prompt = forward
        ? 'Start at ${start.format12h()}. What time is it after ${_durationText(delta)}?'
        : 'Start at ${start.format12h()}. What time was it ${_durationText(delta)} before?';
    final correct = end.format12h();
    final options = _timeOptions(correct, end, step: 15);
    final explanation = forward
        ? 'Start at ${start.format12h()}. Move forward ${_durationText(delta)}. You land on ${end.format12h()}.'
        : 'Start at ${start.format12h()}. Move back ${_durationText(delta)}. You land on ${end.format12h()}.';
    return ElapsedQuestion(
      id: 'm-$index-${start.totalMinutes}-$delta',
      startTime: start,
      deltaMinutes: delta,
      direction: direction,
      questionType: ElapsedQuestionType.endTime,
      prompt: prompt,
      options: options,
      correctAnswer: correct,
      explanation: explanation,
      difficulty: 'medium',
    );
  }

  ElapsedQuestion _hard(int index) {
    final startHour = _random.nextInt(12);
    final startMinute = _random.nextInt(12) * 5;
    final start = TimeValue(hour: startHour, minute: startMinute);
    final delta = ([_random.nextInt(6) + 1, _random.nextInt(6) + 1][_random.nextInt(2)]) * 5 + [10, 20, 25, 35, 40, 50][_random.nextInt(6)];
    final normalizedDelta = ((delta % 55) ~/ 5) * 5 + 10; // 10..60 step 5-ish
    final forward = _random.nextBool();
    final direction = forward ? ElapsedDirection.forward : ElapsedDirection.backward;
    final end = forward ? start.addMinutes(normalizedDelta) : start.addMinutes(-normalizedDelta);
    final asDuration = _random.nextBool();
    if (asDuration) {
      final prompt = 'The clock shows ${start.format12h()} and then ${end.format12h()}. How many minutes passed?';
      final correct = '$normalizedDelta minutes';
      final options = _durationOptions(normalizedDelta);
      final explanation = 'From ${start.format12h()} to ${end.format12h()} is ${_durationText(normalizedDelta)}.';
      return ElapsedQuestion(
        id: 'h-dur-$index-${start.totalMinutes}-$normalizedDelta',
        startTime: start,
        deltaMinutes: normalizedDelta,
        direction: direction,
        questionType: ElapsedQuestionType.elapsedDuration,
        prompt: prompt,
        options: options,
        correctAnswer: correct,
        explanation: explanation,
        difficulty: 'hard',
      );
    }
    final prompt = forward
        ? 'Start at ${start.format12h()}. What time is it after ${_durationText(normalizedDelta)}?'
        : 'Start at ${start.format12h()}. What time was it ${_durationText(normalizedDelta)} before?';
    final correct = end.format12h();
    final options = _timeOptions(correct, end, step: 5);
    final explanation = forward
        ? 'Count forward ${_durationText(normalizedDelta)} from ${start.format12h()} to reach ${end.format12h()}.'
        : 'Count back ${_durationText(normalizedDelta)} from ${start.format12h()} to reach ${end.format12h()}.';
    return ElapsedQuestion(
      id: 'h-time-$index-${start.totalMinutes}-$normalizedDelta',
      startTime: start,
      deltaMinutes: normalizedDelta,
      direction: direction,
      questionType: ElapsedQuestionType.endTime,
      prompt: prompt,
      options: options,
      correctAnswer: correct,
      explanation: explanation,
      difficulty: 'hard',
    );
  }

  List<String> _timeOptions(String correct, TimeValue correctTime, {required int step}) {
    final options = <String>{correct};
    final candidates = <int>[-step * 2, -step, step, step * 2, step * 3, -step * 3];
    candidates.shuffle(_random);
    for (final delta in candidates) {
      if (options.length >= 4) break;
      final t = correctTime.addMinutes(delta);
      options.add(t.format12h());
    }
    while (options.length < 4) {
      options.add(correctTime.addMinutes((_random.nextInt(11) - 5) * step).format12h());
    }
    final list = options.toList()..shuffle(_random);
    return list;
  }

  List<String> _durationOptions(int correct) {
    final options = <int>{correct};
    final deltas = [5, 10, 15, -5, -10, -15, 20, -20];
    deltas.shuffle(_random);
    for (final d in deltas) {
      if (options.length >= 4) break;
      final v = correct + d;
      if (v > 0 && v < 180) options.add(v);
    }
    while (options.length < 4) {
      final v = (correct + (_random.nextInt(8) - 4) * 5).clamp(5, 175);
      options.add(v);
    }
    final list = options.map((m) => '$m minutes').toList()..shuffle(_random);
    return list;
  }

  String _durationText(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0 && m > 0) return '$h hour${h == 1 ? '' : 's'} $m minutes';
    if (h > 0) return '$h hour${h == 1 ? '' : 's'}';
    return '$m minutes';
  }
}
