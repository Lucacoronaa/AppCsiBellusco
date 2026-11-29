const maxSeriesOccurrences = 60;

List<DateTime> weeklyOccurrences({
  required DateTime firstStart,
  required Set<int> weekdays,
  required DateTime until,
}) {
  if (weekdays.isEmpty) {
    return [];
  }

  final lastDay = DateTime(until.year, until.month, until.day, 23, 59);
  final occurrences = <DateTime>[];
  var day = DateTime(firstStart.year, firstStart.month, firstStart.day);

  while (!day.isAfter(lastDay) && occurrences.length < maxSeriesOccurrences) {
    if (weekdays.contains(day.weekday)) {
      occurrences.add(
        DateTime(
          day.year,
          day.month,
          day.day,
          firstStart.hour,
          firstStart.minute,
        ),
      );
    }
    day = DateTime(day.year, day.month, day.day + 1);
  }

  return occurrences;
}
