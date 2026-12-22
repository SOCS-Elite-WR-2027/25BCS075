import 'package:flutter/foundation.dart';

import 'skill_topic.dart';

@immutable
class AttemptRecord {
  final String id;
  final SkillTopic skill;
  final bool correct;
  final String prompt;
  final String userAnswer;
  final String correctAnswer;
  final DateTime at;
  final int? responseMs;

  const AttemptRecord({
    required this.id,
    required this.skill,
    required this.correct,
    required this.prompt,
    required this.userAnswer,
    required this.correctAnswer,
    required this.at,
    this.responseMs,
  });

  factory AttemptRecord.fromJson(Map<String, dynamic> json) {
    return AttemptRecord(
      id: json['id'] as String? ?? '',
      skill: SkillTopic.fromKey(json['skill'] as String? ?? 'hours'),
      correct: json['correct'] as bool? ?? false,
      prompt: json['prompt'] as String? ?? '',
      userAnswer: json['userAnswer'] as String? ?? '',
      correctAnswer: json['correctAnswer'] as String? ?? '',
      at: DateTime.tryParse(json['at'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      responseMs: (json['responseMs'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'skill': skill.key,
        'correct': correct,
        'prompt': prompt,
        'userAnswer': userAnswer,
        'correctAnswer': correctAnswer,
        'at': at.toIso8601String(),
        'responseMs': responseMs,
      };
}

@immutable
class SkillStats {
  final SkillTopic skill;
  final int attempts;
  final int correct;
  final int streak;
  final int bestStreak;
  final DateTime? lastPracticedAt;

  const SkillStats({
    required this.skill,
    this.attempts = 0,
    this.correct = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastPracticedAt,
  });

  double get accuracy => attempts == 0 ? 0 : correct / attempts;
  int get accuracyPercent => (accuracy * 100).round();

  String get masteryLabel {
    if (attempts == 0) return 'New';
    if (accuracy >= 0.8 && attempts >= 5) return 'Mastered';
    return 'Practicing';
  }

  SkillStats copyWith({
    int? attempts,
    int? correct,
    int? streak,
    int? bestStreak,
    DateTime? lastPracticedAt,
  }) {
    return SkillStats(
      skill: skill,
      attempts: attempts ?? this.attempts,
      correct: correct ?? this.correct,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastPracticedAt: lastPracticedAt ?? this.lastPracticedAt,
    );
  }

  factory SkillStats.fromJson(Map<String, dynamic> json) {
    return SkillStats(
      skill: SkillTopic.fromKey(json['skill'] as String? ?? 'hours'),
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      lastPracticedAt: json['lastPracticedAt'] == null
          ? null
          : DateTime.tryParse(json['lastPracticedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'skill': skill.key,
        'attempts': attempts,
        'correct': correct,
        'streak': streak,
        'bestStreak': bestStreak,
        'lastPracticedAt': lastPracticedAt?.toIso8601String(),
      };
}

@immutable
class PracticeSession {
  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final String mode; // learn/routines/challenge
  final String topic;
  final int questions;
  final int correct;
  final int starsEarned;

  const PracticeSession({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.mode,
    required this.topic,
    required this.questions,
    required this.correct,
    this.starsEarned = 0,
  });

  double get accuracy => questions == 0 ? 0 : correct / questions;

  factory PracticeSession.fromJson(Map<String, dynamic> json) {
    return PracticeSession(
      id: json['id'] as String? ?? '',
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      endedAt: DateTime.tryParse(json['endedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      mode: json['mode'] as String? ?? 'learn',
      topic: json['topic'] as String? ?? '',
      questions: (json['questions'] as num?)?.toInt() ?? 0,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      starsEarned: (json['starsEarned'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
        'mode': mode,
        'topic': topic,
        'questions': questions,
        'correct': correct,
        'starsEarned': starsEarned,
      };
}

@immutable
class StickerBadge {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final String unlockRule;
  final DateTime? unlockedAt;

  const StickerBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.unlockRule,
    this.unlockedAt,
  });

  bool get unlocked => unlockedAt != null;

  StickerBadge unlock(DateTime at) => StickerBadge(
        id: id,
        name: name,
        description: description,
        emoji: emoji,
        unlockRule: unlockRule,
        unlockedAt: unlockedAt ?? at,
      );

  factory StickerBadge.fromJson(Map<String, dynamic> json) {
    return StickerBadge(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '⭐',
      unlockRule: json['unlockRule'] as String? ?? '',
      unlockedAt: json['unlockedAt'] == null ? null : DateTime.tryParse(json['unlockedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'emoji': emoji,
        'unlockRule': unlockRule,
        'unlockedAt': unlockedAt?.toIso8601String(),
      };
}

@immutable
class ChildProfile {
  final String name;
  final String avatar; // emoji or icon key

  const ChildProfile({this.name = 'Explorer', this.avatar = '🦊'});

  ChildProfile copyWith({String? name, String? avatar}) {
    return ChildProfile(name: name ?? this.name, avatar: avatar ?? this.avatar);
  }

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    return ChildProfile(
      name: json['name'] as String? ?? 'Explorer',
      avatar: json['avatar'] as String? ?? '🦊',
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'avatar': avatar};
}

@immutable
class AppSettings {
  final bool use24h;
  final String themeMode; // system/light/dark
  final bool showMinuteHelpers;
  final int dailyGoal; // questions per day
  final String defaultDifficulty; // easy/medium/hard
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool reducedMotion;
  final String? parentPin; // optional local 4-digit pin

  const AppSettings({
    this.use24h = false,
    this.themeMode = 'system',
    this.showMinuteHelpers = true,
    this.dailyGoal = 10,
    this.defaultDifficulty = 'easy',
    this.soundEnabled = false,
    this.hapticsEnabled = true,
    this.reducedMotion = false,
    this.parentPin,
  });

  AppSettings copyWith({
    bool? use24h,
    String? themeMode,
    bool? showMinuteHelpers,
    int? dailyGoal,
    String? defaultDifficulty,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? reducedMotion,
    String? parentPin,
    bool clearParentPin = false,
  }) {
    return AppSettings(
      use24h: use24h ?? this.use24h,
      themeMode: themeMode ?? this.themeMode,
      showMinuteHelpers: showMinuteHelpers ?? this.showMinuteHelpers,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      defaultDifficulty: defaultDifficulty ?? this.defaultDifficulty,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      parentPin: clearParentPin ? null : (parentPin ?? this.parentPin),
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      use24h: json['use24h'] as bool? ?? false,
      themeMode: json['themeMode'] as String? ?? 'system',
      showMinuteHelpers: json['showMinuteHelpers'] as bool? ?? true,
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 10,
      defaultDifficulty: json['defaultDifficulty'] as String? ?? 'easy',
      soundEnabled: json['soundEnabled'] as bool? ?? false,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      reducedMotion: json['reducedMotion'] as bool? ?? false,
      parentPin: json['parentPin'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'use24h': use24h,
        'themeMode': themeMode,
        'showMinuteHelpers': showMinuteHelpers,
        'dailyGoal': dailyGoal,
        'defaultDifficulty': defaultDifficulty,
        'soundEnabled': soundEnabled,
        'hapticsEnabled': hapticsEnabled,
        'reducedMotion': reducedMotion,
        'parentPin': parentPin,
      };
}
