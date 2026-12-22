class AppConstants {
  static const String appName = 'ClockWise Kids';
  static const String appVersion = '1.0.0+1';
  static const String appTagline = 'Learn to tell time with playful practice';

  // Bottom navigation / routes
  static const String routeShell = '/';
  static const String routeSettings = '/settings';
  static const String tabLearn = 'Learn';
  static const String tabRoutines = 'Routines';
  static const String tabChallenge = 'Challenge';
  static const String tabParents = 'Parents';
  static const List<String> navTabs = [tabLearn, tabRoutines, tabChallenge, tabParents];

  // Difficulty
  static const String difficultyEasy = 'easy';
  static const String difficultyMedium = 'medium';
  static const String difficultyHard = 'hard';
  static const List<String> difficultyKeys = [difficultyEasy, difficultyMedium, difficultyHard];

  // Skill labels
  static const String skillHours = 'O\'Clock';
  static const String skillHalfHours = 'Half Past';
  static const String skillQuarterHours = 'Quarter Past/To';
  static const String skillFiveMinutes = '5 Minutes';
  static const String skillExactMinutes = 'Every Minute';
}
