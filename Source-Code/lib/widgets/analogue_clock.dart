import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/clock_math.dart';
import '../models/time_value.dart';

class AnalogueClock extends StatefulWidget {
  final TimeValue time;
  final ValueChanged<TimeValue>? onTimeChanged;
  final bool interactive;
  final int snapMinutes;
  final bool showMinuteHelpers;
  final bool showDigital;
  final bool showWords;
  final bool use24h;
  final double size;
  final Color? highlightSectorColor;
  final TimeValue? sectorStart;
  final TimeValue? sectorEnd;

  const AnalogueClock({
    super.key,
    required this.time,
    this.onTimeChanged,
    this.interactive = true,
    this.snapMinutes = 5,
    this.showMinuteHelpers = false,
    this.showDigital = true,
    this.showWords = false,
    this.use24h = false,
    this.size = 280,
    this.highlightSectorColor,
    this.sectorStart,
    this.sectorEnd,
  });

  @override
  State<AnalogueClock> createState() => _AnalogueClockState();
}

class _AnalogueClockState extends State<AnalogueClock> {
  bool? _dragHourHand;

  void _handlePan(Offset localPos) {
    if (!widget.interactive || widget.onTimeChanged == null) return;
    final center = Offset(widget.size / 2, widget.size / 2);
    _dragHourHand ??= ClockMath.isNearHourHand(center: center, point: localPos, time: widget.time);
    final next = ClockMath.timeFromPoint(
      center: center,
      point: localPos,
      current: widget.time,
      adjustHourHand: _dragHourHand!,
      snapMinutes: widget.snapMinutes,
    );
    widget.onTimeChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'Analogue clock showing ${widget.time.toWords()}',
          value: widget.time.format(use24h: widget.use24h),
          increasedValue: widget.time.addMinutes(widget.snapMinutes).format(use24h: widget.use24h),
          decreasedValue: widget.time.addMinutes(-widget.snapMinutes).format(use24h: widget.use24h),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: widget.interactive
                ? (d) {
                    _dragHourHand = null;
                    _handlePan(d.localPosition);
                  }
                : null,
            onPanUpdate: widget.interactive ? (d) => _handlePan(d.localPosition) : null,
            onPanEnd: widget.interactive ? (_) => setState(() => _dragHourHand = null) : null,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _ClockPainter(
                  time: widget.time,
                  colorScheme: scheme,
                  showMinuteHelpers: widget.showMinuteHelpers,
                  activeHandIsHour: _dragHourHand == true,
                  activeHandIsMinute: _dragHourHand == false,
                  sectorStart: widget.sectorStart,
                  sectorEnd: widget.sectorEnd,
                  sectorColor: widget.highlightSectorColor,
                ),
              ),
            ),
          ),
        ),
        if (widget.showDigital) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              widget.time.format(use24h: widget.use24h),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: scheme.onPrimaryContainer),
            ),
          ),
        ],
        if (widget.showWords) ...[
          const SizedBox(height: 8),
          Text(
            widget.time.toWords(),
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _ClockPainter extends CustomPainter {
  final TimeValue time;
  final ColorScheme colorScheme;
  final bool showMinuteHelpers;
  final bool activeHandIsHour;
  final bool activeHandIsMinute;
  final TimeValue? sectorStart;
  final TimeValue? sectorEnd;
  final Color? sectorColor;

  _ClockPainter({
    required this.time,
    required this.colorScheme,
    required this.showMinuteHelpers,
    required this.activeHandIsHour,
    required this.activeHandIsMinute,
    this.sectorStart,
    this.sectorEnd,
    this.sectorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final facePaint = Paint()..color = colorScheme.brightness == Brightness.dark ? AppColors.clockFaceDark : AppColors.clockFace;
    final bezelPaint = Paint()
      ..color = colorScheme.surfaceContainerHighest
      ..style = PaintingStyle.fill;
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = colorScheme.brightness == Brightness.dark ? AppColors.clockOutlineDark : AppColors.clockOutline;

    canvas.drawCircle(center, radius, bezelPaint);
    canvas.drawCircle(center, radius * 0.94, facePaint);
    canvas.drawCircle(center, radius * 0.94, outlinePaint);

    _paintSector(canvas, center, radius);
    _paintTicks(canvas, center, radius);
    _paintNumbers(canvas, center, radius);
    _paintHands(canvas, center, radius);

    // Center pin.
    canvas.drawCircle(center, radius * 0.045, Paint()..color = colorScheme.onSurface);
    canvas.drawCircle(center, radius * 0.02, Paint()..color = colorScheme.surface);
  }

  void _paintSector(Canvas canvas, Offset center, double radius) {
    if (sectorStart == null || sectorEnd == null) return;
    final start = ClockMath.minuteToRadians(sectorStart!.minute) + math.pi / 2;
    final end = ClockMath.minuteToRadians(sectorEnd!.minute) + math.pi / 2;
    var sweep = end - start;
    if (sweep <= 0) sweep += math.pi * 2;
    final paint = Paint()
      ..color = (sectorColor ?? AppColors.afternoon).withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.78),
      start - math.pi / 2,
      sweep,
      true,
      paint,
    );
  }

  void _paintTicks(Canvas canvas, Offset center, double radius) {
    for (int i = 0; i < 60; i++) {
      final angle = (i / 60) * math.pi * 2 - math.pi / 2;
      final isHour = i % 5 == 0;
      final outer = radius * 0.90;
      final inner = radius * (isHour ? 0.78 : 0.84);
      final p1 = Offset(center.dx + math.cos(angle) * inner, center.dy + math.sin(angle) * inner);
      final p2 = Offset(center.dx + math.cos(angle) * outer, center.dy + math.sin(angle) * outer);
      final paint = Paint()
        ..color = (colorScheme.brightness == Brightness.dark ? AppColors.tickDark : AppColors.tick)
            .withValues(alpha: isHour ? 1 : 0.7)
        ..strokeWidth = isHour ? 3 : 1.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, paint);
    }
  }

  void _paintNumbers(Canvas canvas, Offset center, double radius) {
    final textColor = colorScheme.brightness == Brightness.dark ? AppColors.clockNumberDark : AppColors.clockNumber;
    for (int n = 1; n <= 12; n++) {
      final angle = (n / 12) * math.pi * 2 - math.pi / 2;
      final r = radius * 0.64;
      final pos = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
      _paintText(canvas, pos, '$n', fontSize: radius * 0.12, color: textColor, weight: FontWeight.w800);
    }

    if (showMinuteHelpers) {
      for (int n = 1; n <= 12; n++) {
        final minute = (n * 5) % 60;
        final angle = (n / 12) * math.pi * 2 - math.pi / 2;
        final r = radius * 0.48;
        final pos = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
        _paintText(
          canvas,
          pos,
          minute.toString().padLeft(2, '0'),
          fontSize: radius * 0.055,
          color: colorScheme.primary,
          weight: FontWeight.w700,
        );
      }
    }
  }

  void _paintText(Canvas canvas, Offset center, String text, {required double fontSize, required Color color, FontWeight weight = FontWeight.w600}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: fontSize, fontWeight: weight)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _paintHands(Canvas canvas, Offset center, double radius) {
    final minuteAngle = ClockMath.minuteToRadians(time.minute);
    final hourAngle = ClockMath.hourToRadians(time.hour, time.minute);

    _drawHand(
      canvas,
      center,
      angle: hourAngle,
      length: radius * 0.42,
      width: radius * 0.055,
      color: activeHandIsHour ? AppColors.hourHand.withValues(alpha: 1) : AppColors.hourHand,
      glow: activeHandIsHour,
    );
    _drawHand(
      canvas,
      center,
      angle: minuteAngle,
      length: radius * 0.68,
      width: radius * 0.035,
      color: activeHandIsMinute ? AppColors.minuteHand.withValues(alpha: 1) : AppColors.minuteHand,
      glow: activeHandIsMinute,
    );
  }

  void _drawHand(Canvas canvas, Offset center, {required double angle, required double length, required double width, required Color color, required bool glow}) {
    final end = Offset(center.dx + math.cos(angle) * length, center.dy + math.sin(angle) * length);
    if (glow) {
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.25)
        ..strokeWidth = width + 8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(center, end, glowPaint);
    }
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, end, paint);
    canvas.drawCircle(end, width * 0.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ClockPainter old) {
    return old.time != time ||
        old.showMinuteHelpers != showMinuteHelpers ||
        old.activeHandIsHour != activeHandIsHour ||
        old.activeHandIsMinute != activeHandIsMinute ||
        old.colorScheme != colorScheme ||
        old.sectorStart != sectorStart ||
        old.sectorEnd != sectorEnd;
  }
}
