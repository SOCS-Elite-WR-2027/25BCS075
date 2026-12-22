import 'package:flutter/foundation.dart';

import 'time_value.dart';

enum ElapsedQuestionType { endTime, elapsedDuration }

extension ElapsedQuestionTypeX on ElapsedQuestionType {
  String get label {
    switch (this) {
      case ElapsedQuestionType.endTime:
        return 'Find end time';
      case ElapsedQuestionType.elapsedDuration:
        return 'Find elapsed time';
    }
  }
}

enum ElapsedDirection { forward, backward }

@immutable
class ElapsedQuestion {
  final String id;
  final TimeValue startTime;
  final int deltaMinutes;
  final ElapsedDirection direction;
  final ElapsedQuestionType questionType;
  final String prompt;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final String difficulty; // easy, medium, hard

  const ElapsedQuestion({
    required this.id,
    required this.startTime,
    required this.deltaMinutes,
    required this.direction,
    required this.questionType,
    required this.prompt,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.difficulty,
  });

  TimeValue get endTime => direction == ElapsedDirection.forward
      ? startTime.addMinutes(deltaMinutes)
      : startTime.addMinutes(-deltaMinutes);

  factory ElapsedQuestion.fromJson(Map<String, dynamic> json) {
    return ElapsedQuestion(
      id: json['id'] as String? ?? '',
      startTime: TimeValue.fromJson(
        Map<String, dynamic>.from(json['startTime'] as Map? ?? const {}),
      ),
      deltaMinutes: (json['deltaMinutes'] as num?)?.toInt() ?? 0,
      direction: ElapsedDirection.values.firstWhere(
        (d) => d.name == json['direction'],
        orElse: () => ElapsedDirection.forward,
      ),
      questionType: ElapsedQuestionType.values.firstWhere(
        (t) => t.name == json['questionType'],
        orElse: () => ElapsedQuestionType.endTime,
      ),
      prompt: json['prompt'] as String? ?? '',
      options: (json['options'] as List? ?? const []).map((e) => '$e').toList(),
      correctAnswer: json['correctAnswer'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'easy',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'startTime': startTime.toJson(),
        'deltaMinutes': deltaMinutes,
        'direction': direction.name,
        'questionType': questionType.name,
        'prompt': prompt,
        'options': options,
        'correctAnswer': correctAnswer,
        'explanation': explanation,
        'difficulty': difficulty,
      };
}
