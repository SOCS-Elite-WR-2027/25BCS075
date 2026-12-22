import '../models/routine_item.dart';
import '../models/time_value.dart';

class SeedRoutines {
  static const List<RoutineItem> items = [
    RoutineItem(id: 'r1', title: 'Wake Up', description: 'Stretch and start the day.', period: DayPeriod.morning, targetTime: TimeValue(hour: 7, minute: 0), iconName: 'wb_sunny', funFact: 'Waking up at the same time helps your body clock.'),
    RoutineItem(id: 'r2', title: 'Brush Teeth', description: 'Clean teeth before breakfast.', period: DayPeriod.morning, targetTime: TimeValue(hour: 7, minute: 15), iconName: 'cleaning_services', funFact: 'Brushing for two minutes keeps smiles bright.'),
    RoutineItem(id: 'r3', title: 'Eat Breakfast', description: 'Fuel up for learning.', period: DayPeriod.morning, targetTime: TimeValue(hour: 7, minute: 30), iconName: 'breakfast_dining', funFact: 'Breakfast gives your brain morning energy.'),
    RoutineItem(id: 'r4', title: 'Catch the Bus', description: 'Time to go to school.', period: DayPeriod.morning, targetTime: TimeValue(hour: 8, minute: 0), iconName: 'directions_bus', funFact: 'Being on time helps everyone start calmly.'),
    RoutineItem(id: 'r5', title: 'School Starts', description: 'Class begins.', period: DayPeriod.morning, targetTime: TimeValue(hour: 8, minute: 30), iconName: 'school', funFact: 'A clock helps you know when class begins.'),
    RoutineItem(id: 'r6', title: 'Snack Break', description: 'A small healthy snack.', period: DayPeriod.morning, targetTime: TimeValue(hour: 10, minute: 0), iconName: 'apple', funFact: 'Short breaks can help you focus.'),
    RoutineItem(id: 'r7', title: 'Lunch Time', description: 'Eat and relax with friends.', period: DayPeriod.afternoon, targetTime: TimeValue(hour: 12, minute: 0), iconName: 'lunch_dining', funFact: 'Lunch is often around midday.'),
    RoutineItem(id: 'r8', title: 'Story Time', description: 'Read or listen to a story.', period: DayPeriod.afternoon, targetTime: TimeValue(hour: 13, minute: 30), iconName: 'menu_book', funFact: 'Half past 1 means the minute hand points to 6.'),
    RoutineItem(id: 'r9', title: 'Play Outside', description: 'Run and play.', period: DayPeriod.afternoon, targetTime: TimeValue(hour: 15, minute: 0), iconName: 'park', funFact: 'Playing outside is great after school.'),
    RoutineItem(id: 'r10', title: 'Homework Time', description: 'Practice what you learned.', period: DayPeriod.afternoon, targetTime: TimeValue(hour: 16, minute: 15), iconName: 'edit_note', funFact: 'Quarter past means 15 minutes after the hour.'),
    RoutineItem(id: 'r11', title: 'Dinner Time', description: 'Eat with family.', period: DayPeriod.evening, targetTime: TimeValue(hour: 18, minute: 30), iconName: 'dinner_dining', funFact: 'Half past 6 is when the hour hand is between 6 and 7.'),
    RoutineItem(id: 'r12', title: 'Clean Up Toys', description: 'Put toys away.', period: DayPeriod.evening, targetTime: TimeValue(hour: 19, minute: 0), iconName: 'toys', funFact: 'A tidy room makes bedtime easier.'),
    RoutineItem(id: 'r13', title: 'Bath Time', description: 'Get clean and cozy.', period: DayPeriod.evening, targetTime: TimeValue(hour: 19, minute: 45), iconName: 'bathtub', funFact: 'Quarter to 8 means 15 minutes before 8.'),
    RoutineItem(id: 'r14', title: 'Bedtime Story', description: 'A calm story before sleep.', period: DayPeriod.evening, targetTime: TimeValue(hour: 20, minute: 15), iconName: 'auto_stories', funFact: 'Reading before bed can help you relax.'),
    RoutineItem(id: 'r15', title: 'Bedtime', description: 'Lights out and rest.', period: DayPeriod.night, targetTime: TimeValue(hour: 20, minute: 45), iconName: 'bedtime', funFact: 'Sleep helps your body and brain grow.'),
    RoutineItem(id: 'r16', title: 'Lights Out', description: 'Quiet time for sleep.', period: DayPeriod.night, targetTime: TimeValue(hour: 21, minute: 0), iconName: 'nightlight_round', funFact: 'A regular bedtime makes mornings easier.'),
  ];

  static List<RoutineItem> byPeriod(DayPeriod? period) {
    if (period == null) return List<RoutineItem>.from(items);
    return items.where((r) => r.period == period).toList();
  }
}
