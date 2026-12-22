import 'time_value.dart';

class ElapsedQuestion {
  final TimeValue startTime;
  final int deltaMinutes;
  final String questionType;
  final List<String> options;
  final String explanation;
  final String difficulty;

  const ElapsedQuestion({
    required this.startTime,
    required this.deltaMinutes,
    required this.questionType,
    required this.options,
    required this.explanation,
    required this.difficulty,
  });
}
