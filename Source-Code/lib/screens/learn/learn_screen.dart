import 'package:flutter/material.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Learn the Clock', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text('Move the hands, read the time, and practice step by step.', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 16),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Center(child: Icon(Icons.schedule, size: 96)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
