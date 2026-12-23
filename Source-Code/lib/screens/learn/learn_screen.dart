import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/skill_topic.dart';
import '../../models/time_value.dart';
import '../../state/clockwise_controller.dart';
import '../../widgets/analogue_clock.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  bool _exploreMode = true;
  SkillTopic _skill = SkillTopic.hours;
  TimeValue _current = const TimeValue(hour: 3, minute: 0);
  late TimeValue _target;
  bool? _lastCorrect;
  bool _showHint = false;
  int _roundAttempts = 0;
  int _roundCorrect = 0;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _target = _makeTarget(_skill);
  }

  int get _snapForSkill {
    switch (_skill) {
      case SkillTopic.hours:
        return 60;
      case SkillTopic.halfHours:
        return 30;
      case SkillTopic.quarterHours:
        return 15;
      case SkillTopic.fiveMinutes:
        return 5;
      case SkillTopic.exactMinutes:
      case SkillTopic.routines:
      case SkillTopic.elapsedTime:
        return 1;
    }
  }

  TimeValue _makeTarget(SkillTopic skill) {
    final hour = _random.nextInt(12) + 1; // 1-12 for kid-friendly display
    int minute;
    switch (skill) {
      case SkillTopic.hours:
        minute = 0;
        break;
      case SkillTopic.halfHours:
        minute = 30;
        break;
      case SkillTopic.quarterHours:
        minute = const [0, 15, 30, 45][_random.nextInt(4)];
        break;
      case SkillTopic.fiveMinutes:
        minute = _random.nextInt(12) * 5;
        break;
      case SkillTopic.exactMinutes:
      case SkillTopic.routines:
      case SkillTopic.elapsedTime:
        minute = _random.nextInt(60);
        break;
    }
    // Use AM hours for simplicity in learning mode.
    final hour24 = hour % 12;
    return TimeValue(hour: hour24 == 0 ? 0 : hour24, minute: minute);
  }

  void _newTarget() {
    setState(() {
      _target = _makeTarget(_skill);
      _lastCorrect = null;
      _showHint = false;
    });
  }

  Future<void> _checkAnswer() async {
    final correct = _current.hour % 12 == _target.hour % 12 && _current.minute == _target.minute;
    setState(() {
      _lastCorrect = correct;
      _roundAttempts += 1;
      if (correct) _roundCorrect += 1;
    });
    final controller = context.read<ClockWiseController>();
    await controller.recordAttempt(
      skill: _skill,
      correct: correct,
      prompt: 'Set the clock to ${_target.toWords()}',
      userAnswer: _current.format12h(),
      correctAnswer: _target.format12h(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClockWiseController>();
    final skillStats = c.skillStats[_skill];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildModeCard(context),
        const SizedBox(height: 16),
        _buildSkillChips(context),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth > 860;
          final clockCard = _buildClockCard(context, c);
          final side = _buildSideCard(context, skillStats?.accuracyPercent ?? 0, skillStats?.masteryLabel ?? 'New');
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: clockCard),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: side),
              ],
            );
          }
          return Column(children: [clockCard, const SizedBox(height: 16), side]);
        }),
        const SizedBox(height: 16),
        _buildTipCard(context),
      ],
    );
  }

  Widget _buildModeCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Learn the Clock', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Move the hands, read the time, and practice step by step.',
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, icon: Icon(Icons.explore), label: Text('Explore')),
                ButtonSegment(value: false, icon: Icon(Icons.flag), label: Text('Set the Clock')),
              ],
              selected: {_exploreMode},
              onSelectionChanged: (v) => setState(() {
                _exploreMode = v.first;
                _lastCorrect = null;
                _showHint = false;
                if (!_exploreMode) _target = _makeTarget(_skill);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillChips(BuildContext context) {
    final skills = [
      SkillTopic.hours,
      SkillTopic.halfHours,
      SkillTopic.quarterHours,
      SkillTopic.fiveMinutes,
      SkillTopic.exactMinutes,
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: skills.map((s) {
          final selected = s == _skill;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(s.label),
              selected: selected,
              onSelected: (_) => setState(() {
                _skill = s;
                _target = _makeTarget(s);
                _lastCorrect = null;
                _showHint = false;
              }),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildClockCard(BuildContext context, ClockWiseController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (!_exploreMode) ...[
              Text('Set the clock to', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(_target.toWords(), style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 4),
              Text(_target.format(use24h: c.settings.use24h), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
            ] else ...[
              Text('Drag the hands to explore time', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
            ],
            AnalogueClock(
              time: _current,
              interactive: true,
              snapMinutes: _exploreMode ? 1 : _snapForSkill,
              showMinuteHelpers: c.settings.showMinuteHelpers || _showHint,
              showDigital: true,
              showWords: true,
              use24h: c.settings.use24h,
              size: 300,
              onTimeChanged: (t) => setState(() {
                _current = t;
                _lastCorrect = null;
              }),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilterChip(
                  label: const Text('Minute numbers'),
                  selected: c.settings.showMinuteHelpers,
                  onSelected: (v) => c.updateSettings(c.settings.copyWith(showMinuteHelpers: v)),
                ),
                FilterChip(
                  label: const Text('24-hour'),
                  selected: c.settings.use24h,
                  onSelected: (v) => c.updateSettings(c.settings.copyWith(use24h: v)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSideCard(BuildContext context, int accuracyPercent, String mastery) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_exploreMode ? 'Explore Mode' : 'Challenge Mode', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              _exploreMode
                  ? 'Try moving the blue hour hand and orange minute hand. Watch how the time changes.'
                  : 'Match the target time. Use a hint if you need it, then check your answer.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _statRow(context, 'Skill', _skill.label),
            _statRow(context, 'Mastery', '$mastery ($accuracyPercent%)'),
            _statRow(context, 'This round', '$_roundCorrect / $_roundAttempts correct'),
            const SizedBox(height: 16),
            if (!_exploreMode) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _showHint = !_showHint),
                      icon: const Icon(Icons.lightbulb_outline),
                      label: Text(_showHint ? 'Hide hint' : 'Hint'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _checkAnswer,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Check Time'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: _newTarget,
                icon: const Icon(Icons.navigate_next),
                label: const Text('Next Time'),
              ),
              const SizedBox(height: 12),
              if (_lastCorrect != null) _feedbackBanner(context, _lastCorrect!),
              if (_showHint) ...[
                const SizedBox(height: 12),
                _hintCard(context),
              ],
            ] else ...[
              FilledButton.icon(
                onPressed: () => setState(() => _current = const TimeValue(hour: 3, minute: 0)),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset to 3:00'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }

  Widget _feedbackBanner(BuildContext context, bool correct) {
    final color = correct ? AppColors.success : AppColors.retry;
    final bg = correct ? AppColors.successSoft : AppColors.retrySoft;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: color)),
      child: Row(
        children: [
          Icon(correct ? Icons.celebration : Icons.tips_and_updates, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              correct ? 'Great job! You matched ${_target.toWords()}.' : 'Almost! Try again. The target is ${_target.toWords()}.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black87, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hintCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Hint: The short blue hand shows the hour. The long orange hand shows minutes. ${_target.toWords()} means ${_target.format12h()}.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  Widget _buildTipCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [const Icon(Icons.lightbulb), const SizedBox(width: 8), Text('Time Tip', style: Theme.of(context).textTheme.titleLarge)]),
            const SizedBox(height: 8),
            Text(
              'When the minute hand points to 12, it is o\'clock. When it points to 6, it is half past. Each number on the clock also stands for 5 minutes.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
