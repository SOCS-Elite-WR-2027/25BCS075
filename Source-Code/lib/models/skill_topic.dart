enum SkillTopic {
  hours('O\'Clock', 'Tell time to the hour'),
  halfHours('Half Past', 'Tell time to the half hour'),
  quarterHours('Quarter Past/To', 'Tell quarter past and quarter to'),
  fiveMinutes('5 Minutes', 'Count minutes by fives'),
  exactMinutes('Every Minute', 'Read exact minutes'),
  routines('Routines', 'Match daily routines to times'),
  elapsedTime('Elapsed Time', 'Figure out how much time passes');

  final String label;
  final String description;
  const SkillTopic(this.label, this.description);

  String get key => name;

  static SkillTopic fromKey(String key) {
    return SkillTopic.values.firstWhere(
      (e) => e.name == key,
      orElse: () => SkillTopic.hours,
    );
  }
}
