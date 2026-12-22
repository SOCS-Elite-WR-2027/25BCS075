import '../models/routine_item.dart';
import '../models/time_value.dart';

class SeedRoutines {
  static const List<RoutineItem> items = [
    RoutineItem(id: 'r1', title: 'Wake Up', period: 'Morning', targetTime: TimeValue(hour: 7, minute: 0), iconName: 'wb_sunny', funFact: 'A good morning starts with rest.'),
  ];
}
