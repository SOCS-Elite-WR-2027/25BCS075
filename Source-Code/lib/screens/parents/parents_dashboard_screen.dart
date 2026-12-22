import 'package:flutter/material.dart';

class ParentsDashboardScreen extends StatelessWidget {
  const ParentsDashboardScreen({super.key});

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
                Text('Grown-Ups Area', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text('A parent gate will protect progress, settings, and reset controls.', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 16),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_outline),
                  title: Text('Parent dashboard coming next'),
                  subtitle: Text('Mastery, accuracy, streaks, and settings.'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
