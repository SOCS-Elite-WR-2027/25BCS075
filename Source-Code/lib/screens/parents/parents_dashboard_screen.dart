import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/skill_topic.dart';
import '../../state/clockwise_controller.dart';
import '../../widgets/parent_gate.dart';
import 'parent_settings_screen.dart';

class ParentsDashboardScreen extends StatefulWidget {
  final VoidCallback? onCancelToChild;
  const ParentsDashboardScreen({super.key, this.onCancelToChild});

  @override
  State<ParentsDashboardScreen> createState() => _ParentsDashboardScreenState();
}

class _ParentsDashboardScreenState extends State<ParentsDashboardScreen> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClockWiseController>();
    if (!_unlocked) {
      return ParentGate(
        parentPin: c.settings.parentPin,
        onCancel: widget.onCancelToChild ?? () {},
        onUnlocked: () => setState(() => _unlocked = true),
      );
    }
    return _DashboardBody(onLock: () => setState(() => _unlocked = false));
  }
}

class _DashboardBody extends StatelessWidget {
  final VoidCallback onLock;
  const _DashboardBody({required this.onLock});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClockWiseController>();
    final stats = c.skillStats;
    final sessions = c.recentSessions;
    final maxDay = c.last7DayTotals.fold<int>(0, (m, e) => e.value > m ? e.value : m);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: Text('Parent Dashboard', style: Theme.of(context).textTheme.headlineMedium)),
            OutlinedButton.icon(onPressed: onLock, icon: const Icon(Icons.lock), label: const Text('Lock')),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentSettingsScreen())),
              icon: const Icon(Icons.settings),
              label: const Text('Settings'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth > 800;
          final cards = [
            _kpi(context, 'Total Questions', '${c.totalQuestions}', Icons.quiz),
            _kpi(context, 'Overall Accuracy', '${c.overallAccuracyPercent}%', Icons.insights),
            _kpi(context, 'Day Streak', '${c.streakDays}', Icons.local_fire_department),
            _kpi(context, 'Stickers Earned', '${c.unlockedStickerCount}', Icons.auto_awesome),
          ];
          return GridView.count(
            crossAxisCount: wide ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: wide ? 1.5 : 1.35,
            children: cards,
          );
        }),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Skill Mastery', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...SkillTopic.values.map((skill) {
                final s = stats[skill];
                final attempts = s?.attempts ?? 0;
                final pct = s?.accuracyPercent ?? 0;
                final label = s?.masteryLabel ?? 'New';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(skill.label, style: Theme.of(context).textTheme.titleSmall)),
                      Text('$label • $pct% • $attempts tries', style: Theme.of(context).textTheme.bodySmall),
                    ]),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: attempts == 0 ? 0 : pct / 100, minHeight: 10, borderRadius: BorderRadius.circular(8)),
                  ]),
                );
              }),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('7-Day Practice Activity', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Daily goal: ${c.settings.dailyGoal} questions'),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: c.last7DayTotals.map((entry) {
                    final value = entry.value;
                    final heightFactor = maxDay == 0 ? 0.05 : (value / maxDay).clamp(0.05, 1.0);
                    final dayLabel = entry.key.substring(5);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('$value', style: Theme.of(context).textTheme.labelSmall),
                            const SizedBox(height: 4),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: heightFactor.toDouble(),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: value >= c.settings.dailyGoal
                                          ? Theme.of(context).colorScheme.primary
                                          : Theme.of(context).colorScheme.secondary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(dayLabel, style: Theme.of(context).textTheme.labelSmall),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Recent Sessions', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (sessions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No practice sessions yet. When your child plays, session history will appear here.'),
                )
              else
                ...sessions.map((s) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(s.mode == 'learn' ? Icons.schedule : s.mode == 'routines' ? Icons.wb_sunny : Icons.extension),
                      title: Text('${s.mode[0].toUpperCase()}${s.mode.substring(1)} • ${s.topic}'),
                      subtitle: Text('${s.correct}/${s.questions} correct • ${s.endedAt.month}/${s.endedAt.day} ${s.endedAt.hour.toString().padLeft(2, '0')}:${s.endedAt.minute.toString().padLeft(2, '0')}'),
                      trailing: Text('${(s.accuracy * 100).round()}%'),
                    )),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _kpi(BuildContext context, String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon),
          const Spacer(),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
    );
  }
}
