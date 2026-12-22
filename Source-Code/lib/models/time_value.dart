class TimeValue {
  final int hour;
  final int minute;
  const TimeValue({required this.hour, required this.minute});

  String format12h() {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final suffix = hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }
}
