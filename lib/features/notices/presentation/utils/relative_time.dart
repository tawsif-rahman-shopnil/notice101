import 'package:easy_localization/easy_localization.dart';

import '../../../../core/l10n/locale_keys.g.dart';

/// How long ago something happened, before it is turned into words.
sealed class RelativeTime {
  const RelativeTime();

  /// Picks a bucket for [then] as seen at [now], using local calendar days.
  factory RelativeTime.between(DateTime then, DateTime now) {
    final a = then.toLocal();
    final b = now.toLocal();
    final diff = b.difference(a);
    if (diff.inMinutes < 1) return const JustNow();
    if (diff.inMinutes < 60) return MinutesAgo(diff.inMinutes);

    final days = DateTime.utc(
      b.year,
      b.month,
      b.day,
    ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
    if (days == 0 || diff.inHours < 6) return HoursAgo(diff.inHours);
    if (days == 1) return const Yesterday();
    if (days < 7) return ThisWeek(a);
    return OnDate(a);
  }
}

final class JustNow extends RelativeTime {
  const JustNow();
}

final class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);
  final int minutes;
}

final class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);
  final int hours;
}

final class Yesterday extends RelativeTime {
  const Yesterday();
}

final class ThisWeek extends RelativeTime {
  const ThisWeek(this.date);
  final DateTime date;
}

final class OnDate extends RelativeTime {
  const OnDate(this.date);
  final DateTime date;
}

/// Turns a [RelativeTime] into localized words, with localized digits.
String formatRelativeTime(RelativeTime time, String locale) {
  String number(int n) => NumberFormat.decimalPattern(locale).format(n);
  return switch (time) {
    JustNow() => LocaleKeys.notices_time_justNow.tr(),
    MinutesAgo(:final minutes) => LocaleKeys.notices_time_minutesAgo.tr(
      args: [number(minutes)],
    ),
    HoursAgo(:final hours) => LocaleKeys.notices_time_hoursAgo.tr(
      args: [number(hours)],
    ),
    Yesterday() => LocaleKeys.notices_time_yesterday.tr(),
    ThisWeek(:final date) => DateFormat.E(locale).format(date),
    OnDate(:final date) => DateFormat.MMMd(locale).format(date),
  };
}

/// Full date and time, for the opened notice.
String formatFullTimestamp(DateTime time, String locale) =>
    DateFormat.yMMMEd(locale).add_jm().format(time.toLocal());

String formatNumber(int n, String locale) =>
    NumberFormat.decimalPattern(locale).format(n);
