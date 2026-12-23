import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/clockwise_controller.dart';

class StickerBookSheet extends StatelessWidget {
  const StickerBookSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClockWiseController>();
    final stickers = c.stickers;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Sticker Book', style: Theme.of(context).textTheme.headlineSmall)),
                  Text('${c.unlockedStickerCount}/${stickers.length} unlocked'),
                  const SizedBox(width: 8),
                  IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 8),
              Text('Earn stickers by practicing time skills!', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 190,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.86,
                  ),
                  itemCount: stickers.length,
                  itemBuilder: (context, i) {
                    final s = stickers[i];
                    final unlocked = s.unlocked;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Opacity(
                              opacity: unlocked ? 1 : 0.35,
                              child: Text(unlocked ? s.emoji : '🔒', style: const TextStyle(fontSize: 34)),
                            ),
                            const SizedBox(height: 8),
                            Text(s.name, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 6),
                            Text(
                              unlocked ? s.description : s.unlockRule,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (unlocked && s.unlockedAt != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Earned ${s.unlockedAt!.month}/${s.unlockedAt!.day}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
