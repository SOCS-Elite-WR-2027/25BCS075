import 'package:material_ui/material_ui.dart';

class CelebrationOverlay extends StatefulWidget {
  final bool show;
  final String message;
  final Widget child;
  final bool reducedMotion;

  const CelebrationOverlay({
    super.key,
    required this.show,
    required this.message,
    required this.child,
    this.reducedMotion = false,
  });

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didUpdateWidget(covariant CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show && !widget.reducedMotion) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.show)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = Curves.easeOutBack.transform((_controller.value).clamp(0.0, 1.0));
                  final opacity = widget.reducedMotion ? 1.0 : (1.0 - (_controller.value * 0.2)).clamp(0.0, 1.0);
                  return Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: widget.reducedMotion ? 1.0 : (0.9 + (0.1 * t)),
                      child: Card(
                        color: Theme.of(context).colorScheme.tertiaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🎉', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 10),
                              Flexible(child: Text(widget.message, style: Theme.of(context).textTheme.titleMedium)),
                              const SizedBox(width: 10),
                              const Text('⭐', style: TextStyle(fontSize: 22)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
