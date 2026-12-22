import '../models/progress_models.dart';

class SeedStickers {
  static const List<StickerBadge> items = [
    StickerBadge(id: 'first_try', name: 'First Try', description: 'Answer your first question.', emoji: '🌟', unlockRule: 'Complete 1 attempt'),
    StickerBadge(id: 'five_correct', name: 'High Five', description: 'Get 5 correct answers.', emoji: '🖐️', unlockRule: 'Get 5 correct answers'),
    StickerBadge(id: 'ten_correct', name: 'Star Collector', description: 'Get 10 correct answers.', emoji: '⭐', unlockRule: 'Get 10 correct answers'),
    StickerBadge(id: 'streak_3', name: 'On a Roll', description: 'Get 3 correct in a row.', emoji: '🔥', unlockRule: 'Reach a 3-answer streak'),
    StickerBadge(id: 'streak_5', name: 'Clock Hero', description: 'Get 5 correct in a row.', emoji: '🦸', unlockRule: 'Reach a 5-answer streak'),
    StickerBadge(id: 'routine_pro', name: 'Routine Pro', description: 'Finish a routine round.', emoji: '📅', unlockRule: 'Complete a routines round'),
    StickerBadge(id: 'challenge_pro', name: 'Time Traveler', description: 'Finish an elapsed-time round.', emoji: '⏳', unlockRule: 'Complete a challenge round'),
    StickerBadge(id: 'minute_master', name: 'Minute Master', description: 'Master 5-minute skill.', emoji: '🕔', unlockRule: '80%+ accuracy with 5+ attempts in 5 Minutes'),
    StickerBadge(id: 'half_hour_hero', name: 'Half-Hour Hero', description: 'Master half-past skill.', emoji: '🌓', unlockRule: '80%+ accuracy with 5+ attempts in Half Past'),
    StickerBadge(id: 'daily_goal', name: 'Goal Getter', description: 'Reach your daily goal.', emoji: '🎯', unlockRule: 'Hit daily question goal'),
    StickerBadge(id: 'seven_day_streak', name: 'Week Winner', description: 'Practice 7 days in a row.', emoji: '🏆', unlockRule: 'Reach a 7-day streak'),
  ];
}
