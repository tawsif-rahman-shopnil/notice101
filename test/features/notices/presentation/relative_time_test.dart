import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/presentation/utils/relative_time.dart';

void main() {
  final now = DateTime(2026, 12, 9, 14);

  RelativeTime ago(Duration d) => RelativeTime.between(now.subtract(d), now);

  test('buckets', () {
    expect(ago(const Duration(seconds: 20)), isA<JustNow>());
    expect(
      ago(const Duration(minutes: 5)),
      isA<MinutesAgo>().having((t) => t.minutes, 'minutes', 5),
    );
    expect(
      ago(const Duration(hours: 2)),
      isA<HoursAgo>().having((t) => t.hours, 'hours', 2),
    );
    expect(ago(const Duration(hours: 20)), isA<Yesterday>());
    expect(ago(const Duration(days: 3)), isA<ThisWeek>());
    expect(ago(const Duration(days: 12)), isA<OnDate>());
  });

  test('a notice from late last night reads as hours, not "Yesterday"', () {
    final earlyMorning = DateTime(2026, 12, 9, 1);
    expect(
      RelativeTime.between(DateTime(2026, 12, 8, 23), earlyMorning),
      isA<HoursAgo>(),
    );
  });
}
