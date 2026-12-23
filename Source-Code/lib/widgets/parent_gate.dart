import 'package:material_ui/material_ui.dart';

class ParentGate extends StatefulWidget {
  final String? parentPin;
  final VoidCallback onUnlocked;
  final VoidCallback? onCancel;

  const ParentGate({super.key, this.parentPin, required this.onUnlocked, this.onCancel});

  @override
  State<ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<ParentGate> {
  late int _a;
  late int _b;
  final TextEditingController _answer = TextEditingController();
  final TextEditingController _pin = TextEditingController();
  String? _error;
  bool _usePin = false;

  @override
  void initState() {
    super.initState();
    _newQuestion();
    _usePin = widget.parentPin != null && widget.parentPin!.isNotEmpty;
  }

  void _newQuestion() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _a = (now % 7) + 2;
    _b = ((now ~/ 7) % 7) + 2;
    _answer.clear();
    _error = null;
    setState(() {});
  }

  void _unlock() {
    if (_usePin) {
      if (_pin.text.trim() == widget.parentPin) {
        widget.onUnlocked();
      } else {
        setState(() => _error = 'Incorrect PIN. Please try again.');
      }
      return;
    }
    final value = int.tryParse(_answer.text.trim());
    if (value == _a * _b) {
      widget.onUnlocked();
    } else {
      setState(() => _error = 'Not quite. Try the multiplication question again.');
    }
  }

  @override
  void dispose() {
    _answer.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPin = widget.parentPin != null && widget.parentPin!.isNotEmpty;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.lock_outline, size: 28),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Grown-Ups Only', style: Theme.of(context).textTheme.headlineSmall)),
                  ]),
                  const SizedBox(height: 12),
                  Text('To open the parent dashboard, please solve this quick check.', style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  if (hasPin)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Use PIN instead'),
                      value: _usePin,
                      onChanged: (v) => setState(() { _usePin = v; _error = null; }),
                    ),
                  const SizedBox(height: 8),
                  if (_usePin) ...[
                    TextField(
                      controller: _pin,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 4,
                      decoration: const InputDecoration(labelText: '4-digit PIN', counterText: ''),
                      onSubmitted: (_) => _unlock(),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text('What is $_a × $_b ?', style: Theme.of(context).textTheme.headlineMedium),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _answer,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Your answer'),
                      onSubmitted: (_) => _unlock(),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      OutlinedButton(onPressed: widget.onCancel ?? () {}, child: const Text('Cancel')),
                      const SizedBox(width: 12),
                      if (!_usePin) TextButton(onPressed: _newQuestion, child: const Text('New question')),
                      const Spacer(),
                      FilledButton(onPressed: _unlock, child: const Text('Unlock')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
