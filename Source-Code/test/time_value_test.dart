import 'package:flutter_test/flutter_test.dart';
import 'package:clockwise_kids/models/time_value.dart';

void main() {
  group('TimeValue', () {
    test('formats 12h and 24h', () {
      const t = TimeValue(hour: 15, minute: 5);
      expect(t.format12h(), '3:05 PM');
      expect(t.format24h(), '15:05');
    });

    test('natural wording for key teaching cases', () {
      expect(const TimeValue(hour: 3, minute: 0).toWords(), "3 o'clock");
      expect(const TimeValue(hour: 4, minute: 30).toWords(), 'half past 4');
      expect(const TimeValue(hour: 6, minute: 45).toWords(), 'quarter to 7');
      expect(const TimeValue(hour: 7, minute: 10).toWords(), '10 past 7');
    });

    test('addMinutes wraps across day', () {
      const t = TimeValue(hour: 23, minute: 45);
      expect(t.addMinutes(30), const TimeValue(hour: 0, minute: 15));
    });

    test('differenceInMinutes computes elapsed duration', () {
      const start = TimeValue(hour: 9, minute: 30);
      const end = TimeValue(hour: 11, minute: 0);
      expect(end.differenceInMinutes(start), 90);
    });
  });
}
