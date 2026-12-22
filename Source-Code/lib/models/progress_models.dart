class AttemptRecord {
  final String skill;
  final bool correct;
  final DateTime at;

  const AttemptRecord({required this.skill, required this.correct, required this.at});
}

class SkillStats {
  final String skill;
  final int attempts;
  final int correct;

  const SkillStats({required this.skill, required this.attempts, required this.correct});
}

class PracticeSession {
  final DateTime startedAt;
  final int questions;
  final int correct;

  const PracticeSession({required this.startedAt, required this.questions, required this.correct});
}

class StickerBadge {
  final String id;
  final String name;
  final bool unlocked;

  const StickerBadge({required this.id, required this.name, required this.unlocked});
}

class ChildProfile {
  final String name;
  final String avatar;

  const ChildProfile({required this.name, required this.avatar});
}

class AppSettings {
  final bool use24h;
  final String themeMode;
  final int dailyGoal;

  const AppSettings({required this.use24h, required this.themeMode, required this.dailyGoal});
}
