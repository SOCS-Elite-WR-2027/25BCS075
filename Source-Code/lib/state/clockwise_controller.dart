import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/seed_stickers.dart';
import '../models/progress_models.dart';
import '../models/skill_topic.dart';
import '../services/progress_repository.dart';

class ClockWiseController extends ChangeNotifier {
  ClockWiseController({ProgressRepository? repository})
      : _repository = repository ?? ProgressRepository();

  final ProgressRepository _repository;
  final Random _random = Random();

  bool _loaded = false;
  ChildProfile _profile = const ChildProfile();
  AppSettings _settings = const AppSettings();
  Map<SkillTopic, SkillStats> _skillStats = {
    for (final s in SkillTopic.values) s: SkillStats(skill: s),
  };
  List<AttemptRecord> _attempts = <AttemptRecord>[];
  List<PracticeSession> _sessions = <PracticeSession>[];
  List<StickerBadge> _stickers = List<StickerBadge>.from(SeedStickers.items);
  Map<String, int> _dailyTotals = <String, int>{};
  int _streakDays = 0;
  String? _lastPracticeDate;
  StickerBadge? _lastUnlockedSticker;

  bool get loaded => _loaded;
  ChildProfile get profile => _profile;
  AppSettings get settings => _settings;
  Map<SkillTopic, SkillStats> get skillStats => _skillStats;
  List<AttemptRecord> get attempts => List.unmodifiable(_attempts);
  List<PracticeSession> get sessions => List.unmodifiable(_sessions);
  List<StickerBadge> get stickers => List.unmodifiable(_stickers);
  Map<String, int> get dailyTotals => Map.unmodifiable(_dailyTotals);
  int get streakDays => _streakDays;
  StickerBadge? get lastUnlockedSticker => _lastUnlockedSticker;

  ThemeMode get themeMode {
    switch (_settings.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  int get totalQuestions => _skillStats.values.fold<int>(0, (sum, s) => sum + s.attempts);
  int get totalCorrect => _skillStats.values.fold<int>(0, (sum, s) => sum + s.correct);
  double get overallAccuracy => totalQuestions == 0 ? 0 : totalCorrect / totalQuestions;
  int get overallAccuracyPercent => (overallAccuracy * 100).round();
  int get unlockedStickerCount => _stickers.where((s) => s.unlocked).length;
  int get todayTotal => _dailyTotals[ProgressRepository.dayKey(DateTime.now())] ?? 0;

  List<PracticeSession> get recentSessions => _sessions.reversed.take(10).toList();
  List<MapEntry<String, int>> get last7DayTotals {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i));
      final key = ProgressRepository.dayKey(day);
      return MapEntry(key, _dailyTotals[key] ?? 0);
    });
  }

  Future<void> load() async {
    _profile = await _repository.loadProfile();
    _settings = await _repository.loadSettings();
    _skillStats = await _repository.loadSkillStats();
    _attempts = await _repository.loadAttempts();
    _sessions = await _repository.loadSessions();
    _stickers = await _repository.loadStickers();
    _dailyTotals = await _repository.loadDailyTotals();
    _streakDays = await _repository.loadStreak();
    _lastPracticeDate = await _repository.loadLastPracticeDate();
    _loaded = true;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? avatar}) async {
    _profile = _profile.copyWith(name: name, avatar: avatar);
    await _repository.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await updateSettings(_settings.copyWith(themeMode: value));
  }

  Future<void> resetProgress() async {
    await _repository.resetAll();
    _profile = const ChildProfile();
    _settings = const AppSettings();
    _skillStats = {for (final s in SkillTopic.values) s: SkillStats(skill: s)};
    _attempts = <AttemptRecord>[];
    _sessions = <PracticeSession>[];
    _stickers = List<StickerBadge>.from(SeedStickers.items);
    _dailyTotals = <String, int>{};
    _streakDays = 0;
    _lastPracticeDate = null;
    _lastUnlockedSticker = null;
    notifyListeners();
  }

  Future<void> recordAttempt({
    required SkillTopic skill,
    required bool correct,
    required String prompt,
    required String userAnswer,
    required String correctAnswer,
    int? responseMs,
  }) async {
    final now = DateTime.now();
    final attempt = AttemptRecord(
      id: _makeId(),
      skill: skill,
      correct: correct,
      prompt: prompt,
      userAnswer: userAnswer,
      correctAnswer: correctAnswer,
      at: now,
      responseMs: responseMs,
    );
    _attempts = [..._attempts, attempt];
    if (_attempts.length > 200) {
      _attempts = _attempts.sublist(_attempts.length - 200);
    }

    final prev = _skillStats[skill] ?? SkillStats(skill: skill);
    final nextStreak = correct ? prev.streak + 1 : 0;
    _skillStats = {
      ..._skillStats,
      skill: prev.copyWith(
        attempts: prev.attempts + 1,
        correct: prev.correct + (correct ? 1 : 0),
        streak: nextStreak,
        bestStreak: max(prev.bestStreak, nextStreak),
        lastPracticedAt: now,
      ),
    };

    _updateDailyTotalsAndStreak(now);
    await _unlockEligibleStickers(now);

    await _repository.saveAttempts(_attempts);
    await _repository.saveSkillStats(_skillStats);
    await _repository.saveDailyTotals(_dailyTotals);
    await _repository.saveStreak(_streakDays);
    await _repository.saveLastPracticeDate(_lastPracticeDate ?? ProgressRepository.dayKey(now));
    await _repository.saveStickers(_stickers);
    notifyListeners();
  }

  Future<void> recordSession({
    required String mode,
    required String topic,
    required int questions,
    required int correct,
    int starsEarned = 0,
  }) async {
    final now = DateTime.now();
    final session = PracticeSession(
      id: _makeId(),
      startedAt: now.subtract(const Duration(minutes: 2)),
      endedAt: now,
      mode: mode,
      topic: topic,
      questions: questions,
      correct: correct,
      starsEarned: starsEarned,
    );
    _sessions = [..._sessions, session];
    if (_sessions.length > 50) {
      _sessions = _sessions.sublist(_sessions.length - 50);
    }
    await _unlockEligibleStickers(now, mode: mode);
    await _repository.saveSessions(_sessions);
    await _repository.saveStickers(_stickers);
    notifyListeners();
  }

  void clearLastUnlockedSticker() {
    _lastUnlockedSticker = null;
  }

  void _updateDailyTotalsAndStreak(DateTime now) {
    final key = ProgressRepository.dayKey(now);
    _dailyTotals = {..._dailyTotals, key: (_dailyTotals[key] ?? 0) + 1};

    if (_lastPracticeDate == null) {
      _streakDays = 1;
      _lastPracticeDate = key;
      return;
    }
    if (_lastPracticeDate == key) return;

    final last = DateTime.tryParse(_lastPracticeDate!);
    final today = DateTime(now.year, now.month, now.day);
    if (last != null) {
      final lastDay = DateTime(last.year, last.month, last.day);
      final diff = today.difference(lastDay).inDays;
      if (diff == 1) {
        _streakDays += 1;
      } else if (diff > 1) {
        _streakDays = 1;
      }
    } else {
      _streakDays = 1;
    }
    _lastPracticeDate = key;
  }

  Future<void> _unlockEligibleStickers(DateTime now, {String? mode}) async {
    bool changed = false;
    final unlockedIds = _stickers.where((s) => s.unlocked).map((s) => s.id).toSet();

    bool shouldUnlock(String id) {
      if (unlockedIds.contains(id)) return false;
      switch (id) {
        case 'first_try':
          return totalQuestions >= 1;
        case 'five_correct':
          return totalCorrect >= 5;
        case 'ten_correct':
          return totalCorrect >= 10;
        case 'streak_3':
          return _skillStats.values.any((s) => s.bestStreak >= 3);
        case 'streak_5':
          return _skillStats.values.any((s) => s.bestStreak >= 5);
        case 'routine_pro':
          return mode == 'routines' || _sessions.any((s) => s.mode == 'routines');
        case 'challenge_pro':
          return mode == 'challenge' || _sessions.any((s) => s.mode == 'challenge');
        case 'minute_master':
          final s = _skillStats[SkillTopic.fiveMinutes];
          return s != null && s.attempts >= 5 && s.accuracy >= 0.8;
        case 'half_hour_hero':
          final s = _skillStats[SkillTopic.halfHours];
          return s != null && s.attempts >= 5 && s.accuracy >= 0.8;
        case 'daily_goal':
          return todayTotal >= _settings.dailyGoal;
        case 'seven_day_streak':
          return _streakDays >= 7;
        default:
          return false;
      }
    }

    _stickers = _stickers.map((s) {
      if (shouldUnlock(s.id)) {
        changed = true;
        unlockedIds.add(s.id);
        final unlocked = s.unlock(now);
        _lastUnlockedSticker = unlocked;
        return unlocked;
      }
      return s;
    }).toList();

    if (changed) {
      await _repository.saveStickers(_stickers);
    }
  }

  String _makeId() => '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(9999)}';
}
