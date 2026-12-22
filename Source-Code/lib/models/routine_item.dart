import 'package:flutter/foundation.dart';

import 'time_value.dart';

enum DayPeriod { morning, afternoon, evening, night }

extension DayPeriodX on DayPeriod {
  String get label {
    switch (this) {
      case DayPeriod.morning:
        return 'Morning';
      case DayPeriod.afternoon:
        return 'Afternoon';
      case DayPeriod.evening:
        return 'Evening';
      case DayPeriod.night:
        return 'Night';
    }
  }
}

@immutable
class RoutineItem {
  final String id;
  final String title;
  final String description;
  final DayPeriod period;
  final TimeValue targetTime;
  final String iconName;
  final String funFact;

  const RoutineItem({
    required this.id,
    required this.title,
    required this.description,
    required this.period,
    required this.targetTime,
    required this.iconName,
    required this.funFact,
  });

  factory RoutineItem.fromJson(Map<String, dynamic> json) {
    return RoutineItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      period: DayPeriod.values.firstWhere(
        (p) => p.name == json['period'],
        orElse: () => DayPeriod.morning,
      ),
      targetTime: TimeValue.fromJson(
        Map<String, dynamic>.from(json['targetTime'] as Map? ?? const {}),
      ),
      iconName: json['iconName'] as String? ?? 'schedule',
      funFact: json['funFact'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'period': period.name,
        'targetTime': targetTime.toJson(),
        'iconName': iconName,
        'funFact': funFact,
      };
}
