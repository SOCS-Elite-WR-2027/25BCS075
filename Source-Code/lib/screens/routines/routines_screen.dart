import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/routine_game_engine.dart';
import '../../data/seed_routines.dart';
import '../../models/routine_item.dart';
import '../../models/skill_topic.dart';
import '../../models/time_value.dart';
import '../../state/clockwise_controller.dart';
import '../../widgets/analogue_clock.dart';

class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  final RoutineGameEngine _engine = RoutineGameEngine();
  DayPeriod? _period;
  RoutineQuestionMode _mode = RoutineQuestionMode.matchClock;
  List<RoutineRoundQuestion> _questions = [];
  int _index = 0;
  int _score = 0;
  bool _finished = false;
  TimeValue _setClockValue = const TimeValue(hour: 7, minute: 0);
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    _questions = _engine.buildRound(period: _period, count: 5, mode: _mode);
    _index = 0;
    _score = 0;
    _finished = false;
    _feedback = null;
    _setClockValue = const TimeValue(hour: 7, minute: 0);
    setState(() {});
  }

  RoutineRoundQuestion get _current => _questions[_index];

  Future<void> _answer(TimeValue answer) async {
    if (_finished) return;
    final q = _current;
    final correct = _engine.isCorrect(q.routine, answer);
    final controller = context.read<ClockWiseController>();
    await controller.recordAttempt(
      skill: SkillTopic.routines,
      correct: correct,
      prompt: 'Routine: ${q.routine.title}',
      userAnswer: answer.format12h(),
      correctAnswer: q.routine.targetTime.format12h(),
    );

    setState(() {
      _questions[_index] = q.copyWith(selected: answer, correct: correct);
      if (correct) _score++;
      _feedback = correct
          ? 'Nice match! ${q.routine.title} is at ${q.routine.targetTime.toWords()}.'
          : 'Not quite. ${q.routine.title} is at ${q.routine.targetTime.toWords()}.';
    });

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
      await controller.recordSession(
        mode: 'routines',
        topic: _period?.label ?? 'All Day',
        questions: _questions.length,
        correct: _score,
        starsEarned: _score,
      );
    } else {
      setState(() {
        _index++;
        _feedback = null;
        _setClockValue = const TimeValue(hour: 7, minute: 0);
      });
    }
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'wb_sunny': return Icons.wb_sunny;
      case 'cleaning_services': return Icons.cleaning_services;
      case 'breakfast_dining': return Icons.breakfast_dining;
      case 'directions_bus': return Icons.directions_bus;
      case 'school': return Icons.school;
      case 'apple': return Icons.apple;
      case 'lunch_dining': return Icons.lunch_dining;
      case 'menu_book': return Icons.menu_book;
      case 'park': return Icons.park;
      case 'edit_note': return Icons.edit_note;
      case 'dinner_dining': return Icons.dinner_dining;
      case 'toys': return Icons.toys;
      case 'bathtub': return Icons.bathtub;
      case 'auto_stories': return Icons.auto_stories;
      case 'bedtime': return Icons.bedtime;
      case 'nightlight_round': return Icons.nightlight_round;
      default: return Icons.schedule;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Routines', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text('Match clocks to everyday activities. Pick a time period and play a 5-question round.'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [
                    ChoiceChip(label: const Text('All Day'), selected: _period == null, onSelected: (_) { _period = null; _startRound(); }),
                    ...DayPeriod.values.map((p) => ChoiceChip(label: Text(p.label), selected: _period == p, onSelected: (_) { _period = p; _startRound(); })),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(label: const Text('Match the Clock'), selected: _mode == RoutineQuestionMode.matchClock, onSelected: (_) { _mode = RoutineQuestionMode.matchClock; _startRound(); }),
                    ChoiceChip(label: const Text('Set the Routine Time'), selected: _mode == RoutineQuestionMode.setClock, onSelected: (_) { _mode = RoutineQuestionMode.setClock; _startRound(); }),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_finished) _buildSummary(context) else _buildQuestion(context),
      ],
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final q = _current;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Question ${_index + 1} of ${_questions.length}', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Chip(label: Text('Score $_score')),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 28, child: Icon(_iconFor(q.routine.iconName), size: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(q.routine.title, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(q.routine.description),
                      const SizedBox(height: 6),
                      Chip(label: Text(q.routine.period.label), visualDensity: VisualDensity.compact),
                    ]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _mode == RoutineQuestionMode.matchClock ? 'Which clock shows the right time?' : 'Set the clock to the right time for this routine.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (_mode == RoutineQuestionMode.matchClock)
              _buildClockOptions(context, q)
            else
              _buildSetClock(context, q),
            if (_feedback != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_questions[_index].correct == true ? AppColors.successSoft : AppColors.retrySoft),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(_feedback!),
              ),
            ],
            const SizedBox(height: 8),
            Text('Fun fact: ${q.routine.funFact}', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildClockOptions(BuildContext context, RoutineRoundQuestion q) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: q.options.length,
      itemBuilder: (context, i) {
        final option = q.options[i];
        final answered = q.selected != null;
        final isSelected = q.selected == option;
        final isCorrectOption = q.routine.targetTime.hour % 12 == option.hour % 12 && q.routine.targetTime.minute == option.minute;
        Color? border;
        if (answered && isCorrectOption) border = AppColors.success;
        if (answered && isSelected && !isCorrectOption) border = AppColors.retry;
        return InkWell(
          onTap: answered ? null : () => _answer(option),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border ?? Theme.of(context).colorScheme.outlineVariant, width: border != null ? 2.5 : 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnalogueClock(time: option, interactive: false, showDigital: true, showWords: false, size: 150),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSetClock(BuildContext context, RoutineRoundQuestion q) {
    return Column(
      children: [
        AnalogueClock(
          time: _setClockValue,
          interactive: q.selected == null,
          snapMinutes: 5,
          showMinuteHelpers: true,
          showDigital: true,
          showWords: true,
          size: 280,
          onTimeChanged: (t) => setState(() => _setClockValue = t),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: q.selected != null ? null : () => _answer(_setClockValue),
          icon: const Icon(Icons.check),
          label: const Text('Check My Time'),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Round Complete!', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('You got $_score out of ${_questions.length} correct.', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_score >= 4 ? 'Amazing routine skills!' : 'Good practice! Try another round to get even better.'),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: _startRound, icon: const Icon(Icons.replay), label: const Text('Play Again')),
          ],
        ),
      ),
    );
  }
}
