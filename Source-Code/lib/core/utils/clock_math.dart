class ClockMath {
  static double normalizeHour(int hour) => (hour % 12).toDouble();
  static double minuteToDegrees(int minute) => minute * 6.0;
}
