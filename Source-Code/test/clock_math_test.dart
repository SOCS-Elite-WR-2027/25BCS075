import 'package:flutter_test/flutter_test.dart';
import 'package:clockwise_kids/core/utils/clock_math.dart';
import 'package:clockwise_kids/models/time_value.dart';

void main() {
  group('ClockMath', () {
    test('snapMinute snaps to nearest interval', () {
      expect(ClockMath.snapMinute(2, 5), 0);
      expect(ClockMath.snapMinute(3, 5), 5);
      expect(ClockMath.snapMinute(59, 5), 0);
      expect(ClockMath.snapMinute(14, 15), 15);
    });

    test('minuteFromRadians maps top to 0 minutes', () {
      final minute = ClockMath.minuteFromRadians(-3.141592653589793 / 2, snapMinutes: 1);
      expect(minute, 0);
    });

    test('timeFromPoint sets minute when dragging minute hand', () {
      const center = Offset(100, 100);
      const point = Offset(100, 10); // top
      final result = ClockMath.timeFromPoint(
        center: center,
        point: point,
        current: const TimeValue(hour: 3, minute: 25),
        adjustHourHand: false,
        snapMinutes: 5,
      );
      expect(result.hour, 3);
      expect(result.minute, 0);
    });

    test('timeFromPoint wraps hour forward across 12', () {
      const center = Offset(100, 100);
      const point = Offset(110, 10); // near top
      final result = ClockMath.timeFromPoint(
        center: center,
        point: point,
        current: const TimeValue(hour: 3, minute: 55),
        adjustHourHand: false,
        snapMinutes: 5,
      );
      expect(result.minute, 0);
      expect(result.hour, 4);
    });
  });
}
