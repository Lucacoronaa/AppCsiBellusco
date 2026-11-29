import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/features/events/domain/weekly_series.dart';

void main() {
  test('genera martedì e giovedì fino alla data di fine', () {
    final occurrences = weeklyOccurrences(
      firstStart: DateTime(2026, 12, 1, 20, 30),
      weekdays: {DateTime.tuesday, DateTime.thursday},
      until: DateTime(2026, 12, 10),
    );

    expect(occurrences, [
      DateTime(2026, 12, 1, 20, 30),
      DateTime(2026, 12, 3, 20, 30),
      DateTime(2026, 12, 8, 20, 30),
      DateTime(2026, 12, 10, 20, 30),
    ]);
  });

  test("mantiene l'orario dopo il cambio dell'ora legale", () {
    final occurrences = weeklyOccurrences(
      firstStart: DateTime(2027, 3, 23, 20, 30),
      weekdays: {DateTime.tuesday},
      until: DateTime(2027, 3, 31),
    );

    expect(occurrences, hasLength(2));
    expect(occurrences.last.hour, 20);
    expect(occurrences.last.minute, 30);
  });

  test('restituisce una lista vuota senza giorni scelti', () {
    final occurrences = weeklyOccurrences(
      firstStart: DateTime(2026, 12, 1, 20, 30),
      weekdays: {},
      until: DateTime(2026, 12, 31),
    );

    expect(occurrences, isEmpty);
  });

  test('si ferma al numero massimo di eventi', () {
    final occurrences = weeklyOccurrences(
      firstStart: DateTime(2026, 12, 1, 20, 30),
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      until: DateTime(2030),
    );

    expect(occurrences, hasLength(maxSeriesOccurrences));
  });
}
