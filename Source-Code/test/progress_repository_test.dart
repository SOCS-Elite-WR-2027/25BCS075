import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clockwise_kids/models/progress_models.dart';
import 'package:clockwise_kids/models/skill_topic.dart';
import 'package:clockwise_kids/services/progress_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProgressRepository', () {
    test('returns safe defaults when storage is empty/corrupt', () async {
      SharedPreferences.setMockInitialValues({
        ProgressRepository.profileKey: '{bad json',
        ProgressRepository.settingsKey: 'not-json',
        ProgressRepository.skillStatsKey: '[]',
      });
      final repo = ProgressRepository();
      final profile = await repo.loadProfile();
      final settings = await repo.loadSettings();
      final stats = await repo.loadSkillStats();

      expect(profile.name, 'Explorer');
      expect(settings.dailyGoal, 10);
      expect(stats.length, SkillTopic.values.length);
      expect(stats[SkillTopic.hours]?.attempts, 0);
    });

    test('persists and reloads progress data', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      const profile = ChildProfile(name: 'Mina', avatar: '🐼');
      const settings = AppSettings(use24h: true, dailyGoal: 12, defaultDifficulty: 'medium');
      final stats = {
        for (final s in SkillTopic.values) s: SkillStats(skill: s),
        SkillTopic.hours: const SkillStats(skill: SkillTopic.hours, attempts: 3, correct: 2, streak: 2, bestStreak: 2),
      };

      await repo.saveProfile(profile);
      await repo.saveSettings(settings);
      await repo.saveSkillStats(stats);
      await repo.saveStreak(4);
      await repo.saveLastPracticeDate('2026-12-22');
      await repo.saveDailyTotals({'2026-12-22': 5});

      expect((await repo.loadProfile()).name, 'Mina');
      expect((await repo.loadSettings()).use24h, true);
      expect((await repo.loadSkillStats())[SkillTopic.hours]?.correct, 2);
      expect(await repo.loadStreak(), 4);
      expect(await repo.loadLastPracticeDate(), '2026-12-22');
      expect((await repo.loadDailyTotals())['2026-12-22'], 5);
    });
  });
}
