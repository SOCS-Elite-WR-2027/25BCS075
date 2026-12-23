import 'dart:math' as math;
import 'dart:ui' show Offset;

import '../../models/time_value.dart';

class ClockMath {
  static const double twoPi = math.pi * 2;

  static double hourToRadians(int hour, int minute) {
    final h = (hour % 12) + (minute / 60.0);
    return (h / 12.0) * twoPi - math.pi / 2;
  }

  static double minuteToRadians(int minute) {
    return (minute / 60.0) * twoPi - math.pi / 2;
  }

  static double radiansFromCenter(Offset center, Offset point) {
    return math.atan2(point.dy - center.dy, point.dx - center.dx);
  }

  static int minuteFromRadians(double radians, {int snapMinutes = 1}) {
    // Convert atan2 angle (0 at +x axis) to minute angle (0 at top).
    var normalized = (radians + math.pi / 2) % twoPi;
    if (normalized < 0) normalized += twoPi;
    final rawMinute = (normalized / twoPi) * 60.0;
    final snapped = snapMinute(rawMinute.round() % 60, snapMinutes);
    return snapped;
  }

  static int snapMinute(int minute, int snapMinutes) {
    final snap = snapMinutes <= 0 ? 1 : snapMinutes;
    final wrapped = ((minute % 60) + 60) % 60;
    final snapped = (wrapped / snap).round() * snap;
    return snapped % 60;
  }

  static TimeValue timeFromPoint({
    required Offset center,
    required Offset point,
    required TimeValue current,
    required bool adjustHourHand,
    int snapMinutes = 1,
  }) {
    final radians = radiansFromCenter(center, point);
    if (adjustHourHand) {
      var normalized = (radians + math.pi / 2) % twoPi;
      if (normalized < 0) normalized += twoPi;
      var hour12 = ((normalized / twoPi) * 12.0).round() % 12;
      if (hour12 == 0) hour12 = 12;
      // Preserve AM/PM based on current hour.
      final isPm = current.hour >= 12;
      var hour24 = hour12 % 12;
      if (isPm) hour24 += 12;
      if (!isPm && hour24 == 12) hour24 = 0;
      return TimeValue(hour: hour24, minute: current.minute);
    }

    final minute = minuteFromRadians(radians, snapMinutes: snapMinutes);
    // Handle wrap-around when dragging minute hand across 12.
    var hour = current.hour;
    final diff = minute - current.minute;
    if (diff > 45) {
      hour = (hour - 1) % 24;
      if (hour < 0) hour += 24;
    } else if (diff < -45) {
      hour = (hour + 1) % 24;
    }
    return TimeValue(hour: hour, minute: minute);
  }

  static bool isNearHourHand({
    required Offset center,
    required Offset point,
    required TimeValue time,
  }) {
    final hourAngle = hourToRadians(time.hour, time.minute);
    final minuteAngle = minuteToRadians(time.minute);
    final touchAngle = radiansFromCenter(center, point);
    final dHour = _angularDistance(touchAngle, hourAngle);
    final dMinute = _angularDistance(touchAngle, minuteAngle);
    final radius = (point - center).distance;
    // If touch is close to center or clearly closer to hour angle, choose hour.
    if (radius < 55) return dHour <= dMinute;
    return dHour < dMinute - 0.15;
  }

  static double _angularDistance(double a, double b) {
    var diff = (a - b).abs() % twoPi;
    if (diff > math.pi) diff = twoPi - diff;
    return diff;
  }

  static String handLabelForMinute(int minute) => '${minute.toString().padLeft(2, '0')} minutes';
}
