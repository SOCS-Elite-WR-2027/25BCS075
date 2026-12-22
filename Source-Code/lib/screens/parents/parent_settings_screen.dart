import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/progress_models.dart';
import '../../state/clockwise_controller.dart';

class ParentSettingsScreen extends StatefulWidget {
  const ParentSettingsScreen({super.key});

  @override
  State<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends State<ParentSettingsScreen> {
  late TextEditingController _name;
  late TextEditingController _pin;
  bool _initialized = false;

  static const _avatars = ['🦊', '🐼', '🐯', '🐸', '🦄', '🐶', '🐱', '🚀'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final s = context.read<ClockWiseController>();
    _name = TextEditingController(text: s.profile.name);
    _pin = TextEditingController(text: s.settings.parentPin ?? '');
    _initialized = true;
  }

  @override
  void dispose() {
    if (_initialized) {
      _name.dispose();
      _pin.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ClockWiseController>();
    final settings = c.settings;
    final profile = c.profile;

    return Scaffold(
      appBar: AppBar(title: const Text('Parent Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Child Profile', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Display name'),
                  onSubmitted: (v) => c.updateProfile(name: v.trim().isEmpty ? 'Explorer' : v.trim()),
                ),
                const SizedBox(height: 12),
                Text('Avatar', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _avatars.map((a) {
                    final selected = a == profile.avatar;
                    return ChoiceChip(
                      label: Text(a, style: const TextStyle(fontSize: 22)),
                      selected: selected,
                      onSelected: (_) => c.updateProfile(avatar: a),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: () => c.updateProfile(name: _name.text.trim().isEmpty ? 'Explorer' : _name.text.trim()),
                  child: const Text('Save Name'),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Learning Preferences', style: Theme.of(context).textTheme.titleLarge),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use 24-hour clock'),
                  value: settings.use24h,
                  onChanged: (v) => c.updateSettings(settings.copyWith(use24h: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show minute helper numbers by default'),
                  value: settings.showMinuteHelpers,
                  onChanged: (v) => c.updateSettings(settings.copyWith(showMinuteHelpers: v)),
                ),
                Text('Daily goal: ${settings.dailyGoal} questions'),
                Slider(
                  value: settings.dailyGoal.toDouble(),
                  min: 5,
                  max: 30,
                  divisions: 25,
                  label: '${settings.dailyGoal}',
                  onChanged: (v) => c.updateSettings(settings.copyWith(dailyGoal: v.round())),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: settings.defaultDifficulty,
                  decoration: const InputDecoration(labelText: 'Default difficulty'),
                  items: const [
                    DropdownMenuItem(value: 'easy', child: Text('Easy')),
                    DropdownMenuItem(value: 'medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'hard', child: Text('Hard')),
                  ],
                  onChanged: (v) => c.updateSettings(settings.copyWith(defaultDifficulty: v ?? 'easy')),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('App Preferences', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: settings.themeMode,
                  decoration: const InputDecoration(labelText: 'Theme mode'),
                  items: const [
                    DropdownMenuItem(value: 'system', child: Text('System')),
                    DropdownMenuItem(value: 'light', child: Text('Light')),
                    DropdownMenuItem(value: 'dark', child: Text('Dark')),
                  ],
                  onChanged: (v) async {
                    final mode = v ?? 'system';
                    await c.updateSettings(settings.copyWith(themeMode: mode));
                    await c.setThemeMode(mode == 'light' ? ThemeMode.light : mode == 'dark' ? ThemeMode.dark : ThemeMode.system);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sound effects (visual/app feedback only)'),
                  value: settings.soundEnabled,
                  onChanged: (v) => c.updateSettings(settings.copyWith(soundEnabled: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Haptics'),
                  value: settings.hapticsEnabled,
                  onChanged: (v) => c.updateSettings(settings.copyWith(hapticsEnabled: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reduced motion'),
                  value: settings.reducedMotion,
                  onChanged: (v) => c.updateSettings(settings.copyWith(reducedMotion: v)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pin,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: const InputDecoration(labelText: 'Optional parent PIN (4 digits)', counterText: ''),
                ),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  FilledButton.tonal(
                    onPressed: () {
                      final pin = _pin.text.trim();
                      if (pin.isEmpty) {
                        c.updateSettings(settings.copyWith(clearParentPin: true));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN removed.')));
                        return;
                      }
                      if (pin.length != 4 || int.tryParse(pin) == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a 4-digit PIN or leave blank.')));
                        return;
                      }
                      c.updateSettings(settings.copyWith(parentPin: pin));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN saved.')));
                    },
                    child: const Text('Save PIN'),
                  ),
                  TextButton(
                    onPressed: () { _pin.clear(); c.updateSettings(settings.copyWith(clearParentPin: true)); },
                    child: const Text('Clear PIN'),
                  ),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Danger Zone', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 8),
                const Text('This clears local progress, stickers, sessions, and settings on this device/browser.'),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error, foregroundColor: Theme.of(context).colorScheme.onError),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Reset all progress?'),
                        content: const Text('This will remove progress, stickers, and settings from this device.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue')),
                        ],
                      ),
                    );
                    if (confirmed != true || !context.mounted) return;
                    final confirmed2 = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Are you sure?'),
                        content: const Text('This cannot be undone.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Go back')),
                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset everything')),
                        ],
                      ),
                    );
                    if (confirmed2 == true && context.mounted) {
                      await c.resetProgress();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All progress was reset.')));
                        Navigator.of(context).pop();
                      }
                    }
                  },
                  icon: const Icon(Icons.delete_forever),
                  label: const Text('Reset All Progress'),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
