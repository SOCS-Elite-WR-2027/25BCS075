import 'package:flutter/foundation.dart';

@immutable
class TimeValue {
  final int hour; // 0-23
  final int minute; // 0-59

  const TimeValue({required this.hour, required this.minute})
      : assert(hour >= 0 && hour <= 23),
        assert(minute >= 0 && minute <= 59);

  const TimeValue.zero() : hour = 0, minute = 0;

  factory TimeValue.fromJson(Map<String, dynamic> json) {
    return TimeValue(
      hour: (json['hour'] as num?)?.toInt() ?? 0,
      minute: (json['minute'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'hour': hour, 'minute': minute};

  int get hour12 => hour % 12 == 0 ? 12 : hour % 12;
  String get period => hour >= 12 ? 'PM' : 'AM';
  int get totalMinutes => hour * 60 + minute;

  TimeValue normalized() {
    final total = ((hour * 60 + minute) % (24 * 60) + (24 * 60)) % (24 * 60);
    return TimeValue(hour: total ~/ 60, minute: total % 60);
  }

  TimeValue addMinutes(int delta) {
    final total = hour * 60 + minute + delta;
    final wrapped = ((total % (24 * 60)) + (24 * 60)) % (24 * 60);
    return TimeValue(hour: wrapped ~/ 60, minute: wrapped % 60);
  }

  int differenceInMinutes(TimeValue other) {
    // Positive if this is after other within same day wrap-around context.
    var diff = totalMinutes - other.totalMinutes;
    if (diff < 0) diff += 24 * 60;
    return diff;
  }

  String format24h() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  String format12h({bool includePeriod = true}) {
    final m = minute.toString().padLeft(2, '0');
    final suffix = includePeriod ? ' $period' : '';
    return '$hour12:$m$suffix';
  }

  String format({bool use24h = false, bool includePeriod = true}) {
    return use24h ? format24h() : format12h(includePeriod: includePeriod);
  }

  /// Natural English wording for common teaching cases.
  String toWords() {
    final h = hour12;
    final nextHour = (hour12 % 12) + 1;
    if (minute == 0) return "$h o'clock";
    if (minute == 15) return 'quarter past $h';
    if (minute == 30) return 'half past $h';
    if (minute == 45) return 'quarter to $nextHour';
    if (minute == 5) return '5 past $h';
    if (minute == 10) return '10 past $h';
    if (minute == 20) return '20 past $h';
    if (minute == 25) return '25 past $h';
    if (minute == 35) return '25 to $nextHour';
    if (minute == 40) return '20 to $nextHour';
    if (minute == 50) return '10 to $nextHour';
    if (minute == 55) return '5 to $nextHour';
    if (minute < 30) {
      final unit = minute == 1 ? 'minute' : 'minutes';
      return '$minute $unit past $h';
    }
    final to = 60 - minute;
    final unit = to == 1 ? 'minute' : 'minutes';
    return '$to $unit to $nextHour';
  }

  @override
  String toString() => format12h();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeValue && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}
