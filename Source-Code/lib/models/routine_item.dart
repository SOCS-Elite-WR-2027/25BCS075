import 'time_value.dart';

class RoutineItem {
  final String id;
  final String title;
  final String period;
  final TimeValue targetTime;
  final String iconName;
  final String funFact;

  const RoutineItem({
    required this.id,
    required this.title,
    required this.period,
    required this.targetTime,
    required this.iconName,
    required this.funFact,
  });
}
