import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/elapsed_challenge_engine.dart';
import '../../models/elapsed_question.dart';
import '../../models/skill_topic.dart';
import '../../state/clockwise_controller.dart';
import '../../widgets/analogue_clock.dart';

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final ElapsedChallengeEngine _engine = ElapsedChallengeEngine();
  String _difficulty = 'easy';
  List<ElapsedQuestion> _questions = [];
  int _index = 0;
  int _score = 0;
  bool _finished = false;
  String? _selected;
  bool _showExplanation = false;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    _questions = _engine.buildRound(difficulty: _difficulty, count: 5);
    _index = 0;
    _score = 0;
    _finished = false;
    _selected = null;
    _showExplanation = false;
    setState(() {});
  }

  ElapsedQuestion get _q => _questions[_index];

  Future<void> _pick(String option) async {
    if (_selected != null || _finished) return;
    final correct = option == _q.correctAnswer;
    setState(() {
      _selected = option;
      if (correct) _score++;
      _showExplanation = !correct;
    });
    final c = context.read<ClockWiseController>();
    await c.recordAttempt(
      skill: SkillTopic.elapsedTime,
      correct: correct,
      prompt: _q.prompt,
      userAnswer: option,
      correctAnswer: _q.correctAnswer,
    );
  }

  Future<void> _next() async {
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
      await context.read<ClockWiseController>().recordSession(
            mode: 'challenge',
            topic: _difficulty,
            questions: _questions.length,
            correct: _score,
            starsEarned: _score,
          );
    } else {
      setState(() {
        _index++;
        _selected = null;
        _showExplanation = false;
      });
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
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Time Challenge', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('Solve elapsed-time puzzles. Pick a difficulty and answer 5 questions.'),
              const SizedBox(height: 12),
              Wrap(spacing: 8, children: [
                for (final d in ['easy', 'medium', 'hard'])
                  ChoiceChip(
                    label: Text(d[0].toUpperCase() + d.substring(1)),
                    selected: _difficulty == d,
                    onSelected: (_) {
                      _difficulty = d;
                      _startRound();
                    },
                  ),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        if (_finished) _summary(context) else _questionCard(context),
      ],
    );
  }

  Widget _questionCard(BuildContext context) {
    final q = _q;
    final progress = (_index + (_selected != null ? 1 : 0)) / _questions.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Question ${_index + 1} of ${_questions.length}', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Chip(label: Text('Score $_score')),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress, minHeight: 10, borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 16),
          Text(q.prompt, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 700;
            final clocks = _clockVisual(context, q);
            final answers = _answers(context, q);
            if (wide) {
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: clocks),
                const SizedBox(width: 16),
                Expanded(child: answers),
              ]);
            }
            return Column(children: [clocks, const SizedBox(height: 16), answers]);
          }),
          const SizedBox(height: 12),
          if (_selected != null) ...[
            _resultBanner(context, q),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => setState(() => _showExplanation = !_showExplanation),
              icon: Icon(_showExplanation ? Icons.expand_less : Icons.expand_more),
              label: const Text('Show Me Why'),
            ),
            if (_showExplanation)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(q.explanation),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(onPressed: _next, icon: const Icon(Icons.navigate_next), label: Text(_index + 1 >= _questions.length ? 'See Results' : 'Next Question')),
          ],
        ]),
      ),
    );
  }

  Widget _clockVisual(BuildContext context, ElapsedQuestion q) {
    final showEnd = q.questionType == ElapsedQuestionType.elapsedDuration || _selected != null;
    return Column(children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: [
          Column(children: [
            Text('Start', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            AnalogueClock(
              time: q.startTime,
              interactive: false,
              showDigital: true,
              showWords: false,
              size: 210,
              sectorStart: q.startTime,
              sectorEnd: q.endTime,
              highlightSectorColor: AppColors.afternoon,
            ),
          ]),
          if (showEnd)
            Column(children: [
              Text(q.questionType == ElapsedQuestionType.elapsedDuration ? 'End' : 'Answer'),
              const SizedBox(height: 8),
              AnalogueClock(
                time: q.endTime,
                interactive: false,
                showDigital: true,
                showWords: false,
                size: 210,
              ),
            ]),
        ],
      ),
    ]);
  }

  Widget _answers(BuildContext context, ElapsedQuestion q) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Choose an answer', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...q.options.map((option) {
          final answered = _selected != null;
          final isSelected = _selected == option;
          final isCorrect = option == q.correctAnswer;
          Color? bg;
          Color? fg;
          if (answered && isCorrect) { bg = AppColors.successSoft; fg = Colors.black87; }
          if (answered && isSelected && !isCorrect) { bg = AppColors.retrySoft; fg = Colors.black87; }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FilledButton.tonal(
              style: FilledButton.styleFrom(backgroundColor: bg, foregroundColor: fg, alignment: Alignment.centerLeft),
              onPressed: answered ? null : () => _pick(option),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(option, style: Theme.of(context).textTheme.titleMedium),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _resultBanner(BuildContext context, ElapsedQuestion q) {
    final correct = _selected == q.correctAnswer;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: correct ? AppColors.successSoft : AppColors.retrySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(correct ? 'Correct! ${q.correctAnswer}' : 'Good try. The correct answer is ${q.correctAnswer}.'),
    );
  }

  Widget _summary(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Challenge Complete!', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('You scored $_score out of ${_questions.length}.', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(_score >= 4 ? 'Great time-traveling!' : 'Nice effort. Try another round to practice.'),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _startRound, icon: const Icon(Icons.replay), label: const Text('Play Again')),
        ]),
      ),
    );
  }
}
