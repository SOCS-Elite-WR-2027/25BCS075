import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/clockwise_controller.dart';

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
                ],
              ),
              const SizedBox(height: 8),
              Text('Earn stickers by practicing time skills!', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  controller: scrollController,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.9,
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
                            Text(unlocked ? s.emoji : '🔒', style: const TextStyle(fontSize: 34)),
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
