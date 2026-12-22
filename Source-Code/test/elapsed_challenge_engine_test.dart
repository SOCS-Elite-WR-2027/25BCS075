import 'package:flutter_test/flutter_test.dart';
import 'package:clockwise_kids/data/elapsed_challenge_engine.dart';
import 'package:clockwise_kids/models/elapsed_question.dart';

void main() {
  group('ElapsedChallengeEngine', () {
    test('builds 5 easy questions with valid options', () {
      final engine = ElapsedChallengeEngine();
      final round = engine.buildRound(difficulty: 'easy', count: 5);
      expect(round.length, 5);
      for (final q in round) {
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4);
        expect(q.options.contains(q.correctAnswer), true);
        expect(q.difficulty, 'easy');
      }
    });

    test('builds medium and hard rounds', () {
      final engine = ElapsedChallengeEngine();
      final medium = engine.buildRound(difficulty: 'medium', count: 5);
      final hard = engine.buildRound(difficulty: 'hard', count: 5);
      expect(medium.every((q) => q.difficulty == 'medium'), true);
      expect(hard.every((q) => q.difficulty == 'hard'), true);
      expect(hard.any((q) => q.questionType == ElapsedQuestionType.elapsedDuration) ||
          hard.any((q) => q.questionType == ElapsedQuestionType.endTime), true);
    });

    test('endTime is consistent with start and delta', () {
      final engine = ElapsedChallengeEngine();
      final round = engine.buildRound(difficulty: 'hard', count: 10);
      for (final q in round) {
        final computed = q.direction == ElapsedDirection.forward
            ? q.startTime.addMinutes(q.deltaMinutes)
            : q.startTime.addMinutes(-q.deltaMinutes);
        expect(q.endTime, computed);
      }
    });
  });
}
