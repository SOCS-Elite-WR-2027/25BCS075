import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_stickers.dart';
import '../models/progress_models.dart';
import '../models/skill_topic.dart';

class ProgressRepository {
  static const String profileKey = 'cw_profile';
  static const String settingsKey = 'cw_settings';
  static const String skillStatsKey = 'cw_skill_stats';
  static const String attemptsKey = 'cw_attempts';
  static const String sessionsKey = 'cw_sessions';
  static const String stickersKey = 'cw_stickers';
  static const String dailyTotalsKey = 'cw_daily_totals';
  static const String streakKey = 'cw_streak';
  static const String lastPracticeDateKey = 'cw_last_practice_date';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<ChildProfile> loadProfile() async {
    final prefs = await _prefs;
    return _decodeMap(prefs.getString(profileKey), ChildProfile.fromJson, const ChildProfile());
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _prefs;
    return _decodeMap(prefs.getString(settingsKey), AppSettings.fromJson, const AppSettings());
  }

  Future<Map<SkillTopic, SkillStats>> loadSkillStats() async {
    final prefs = await _prefs;
    final raw = prefs.getString(skillStatsKey);
    final defaults = {for (final s in SkillTopic.values) s: SkillStats(skill: s)};
    if (raw == null || raw.isEmpty) return defaults;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return defaults;
      for (final entry in decoded.entries) {
        final key = entry.key.toString();
        final skill = SkillTopic.fromKey(key);
        final value = entry.value;
        if (value is Map) {
          defaults[skill] = SkillStats.fromJson(Map<String, dynamic>.from(value));
        }
      }
      return defaults;
    } catch (_) {
      return defaults;
    }
  }

  Future<List<AttemptRecord>> loadAttempts() async {
    final prefs = await _prefs;
    return _decodeList(prefs.getString(attemptsKey), AttemptRecord.fromJson);
  }

  Future<List<PracticeSession>> loadSessions() async {
    final prefs = await _prefs;
    return _decodeList(prefs.getString(sessionsKey), PracticeSession.fromJson);
  }

  Future<List<StickerBadge>> loadStickers() async {
    final prefs = await _prefs;
    final saved = _decodeList(prefs.getString(stickersKey), StickerBadge.fromJson);
    if (saved.isEmpty) return List<StickerBadge>.from(SeedStickers.items);
    // Merge with seed definitions so new stickers appear in future updates.
    final byId = {for (final s in saved) s.id: s};
    return SeedStickers.items.map((seed) {
      final existing = byId[seed.id];
      return existing ?? seed;
    }).toList();
  }

  Future<Map<String, int>> loadDailyTotals() async {
    final prefs = await _prefs;
    final raw = prefs.getString(dailyTotalsKey);
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, int>{};
      return decoded.map((k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0));
    } catch (_) {
      return <String, int>{};
    }
  }

  Future<int> loadStreak() async {
    final prefs = await _prefs;
    return prefs.getInt(streakKey) ?? 0;
  }

  Future<String?> loadLastPracticeDate() async {
    final prefs = await _prefs;
    return prefs.getString(lastPracticeDateKey);
  }

  Future<void> saveProfile(ChildProfile profile) async => _saveJson(profileKey, profile.toJson());
  Future<void> saveSettings(AppSettings settings) async => _saveJson(settingsKey, settings.toJson());

  Future<void> saveSkillStats(Map<SkillTopic, SkillStats> stats) async {
    final map = {for (final e in stats.entries) e.key.key: e.value.toJson()};
    await _saveJson(skillStatsKey, map);
  }

  Future<void> saveAttempts(List<AttemptRecord> attempts) async =>
      _saveJson(attemptsKey, attempts.map((e) => e.toJson()).toList());

  Future<void> saveSessions(List<PracticeSession> sessions) async =>
      _saveJson(sessionsKey, sessions.map((e) => e.toJson()).toList());

  Future<void> saveStickers(List<StickerBadge> stickers) async =>
      _saveJson(stickersKey, stickers.map((e) => e.toJson()).toList());

  Future<void> saveDailyTotals(Map<String, int> totals) async => _saveJson(dailyTotalsKey, totals);
  Future<void> saveStreak(int streak) async => (await _prefs).setInt(streakKey, streak);
  Future<void> saveLastPracticeDate(String isoDate) async => (await _prefs).setString(lastPracticeDateKey, isoDate);

  Future<void> resetAll() async {
    final prefs = await _prefs;
    await prefs.remove(profileKey);
    await prefs.remove(settingsKey);
    await prefs.remove(skillStatsKey);
    await prefs.remove(attemptsKey);
    await prefs.remove(sessionsKey);
    await prefs.remove(stickersKey);
    await prefs.remove(dailyTotalsKey);
    await prefs.remove(streakKey);
    await prefs.remove(lastPracticeDateKey);
  }

  Future<void> _saveJson(String key, Object value) async {
    final prefs = await _prefs;
    await prefs.setString(key, jsonEncode(value));
  }

  T _decodeMap<T>(String? raw, T Function(Map<String, dynamic>) fromJson, T fallback) {
    if (raw == null || raw.isEmpty) return fallback;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return fromJson(decoded);
      if (decoded is Map) return fromJson(Map<String, dynamic>.from(decoded));
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  List<T> _decodeList<T>(String? raw, T Function(Map<String, dynamic>) fromJson) {
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <T>[];
      return decoded
          .whereType<Map>()
          .map((e) => fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return <T>[];
    }
  }

  static String dayKey(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }
}
