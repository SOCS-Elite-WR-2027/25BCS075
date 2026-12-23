import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../state/clockwise_controller.dart';
import 'challenge/challenge_screen.dart';
import 'learn/learn_screen.dart';
import 'parents/parents_dashboard_screen.dart';
import 'rewards/sticker_book_sheet.dart';
import 'routines/routines_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  String? _lastCelebratedStickerId;

  void _checkStickerUnlock(ClockWiseController c) {
    final unlocked = c.lastUnlockedSticker;
    if (unlocked == null || unlocked.id == _lastCelebratedStickerId) return;
    _lastCelebratedStickerId = unlocked.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Sticker unlocked: ${unlocked.emoji} ${unlocked.name}!'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => const StickerBookSheet(),
              );
            },
          ),
          duration: const Duration(seconds: 4),
        ),
      );
      c.clearLastUnlockedSticker();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClockWiseController>();
    _checkStickerUnlock(c);
    final pages = <Widget>[
      const LearnScreen(),
      const RoutinesScreen(),
      const ChallengeScreen(),
      ParentsDashboardScreen(onCancelToChild: () => setState(() => _index = 0)),
    ];

    final subtitles = const [
      'Explore and set the clock',
      'Match times to daily routines',
      'Solve elapsed-time puzzles',
      'Grown-ups area',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${c.profile.avatar} Hi, ${c.profile.name}!'),
            Text(subtitles[_index], style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          if (_index != 3)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Chip(
                  avatar: const Icon(Icons.star_rounded, size: 18),
                  label: Text('${c.totalCorrect} stars'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          if (_index != 3)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Chip(
                  avatar: const Icon(Icons.local_fire_department, size: 18),
                  label: Text('${c.streakDays} day'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          if (_index != 3)
            IconButton(
              tooltip: 'Sticker Book',
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => const StickerBookSheet(),
                );
              },
              icon: const Icon(Icons.auto_awesome),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: IndexedStack(index: _index, children: pages),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.schedule_outlined), selectedIcon: Icon(Icons.schedule), label: AppConstants.tabLearn),
          NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny), label: AppConstants.tabRoutines),
          NavigationDestination(icon: Icon(Icons.extension_outlined), selectedIcon: Icon(Icons.extension), label: AppConstants.tabChallenge),
          NavigationDestination(icon: Icon(Icons.family_restroom_outlined), selectedIcon: Icon(Icons.family_restroom), label: AppConstants.tabParents),
        ],
      ),
    );
  }
}
