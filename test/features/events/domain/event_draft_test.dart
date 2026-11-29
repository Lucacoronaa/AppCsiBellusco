import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/features/events/domain/event_draft.dart';
import 'package:squadra_csi/features/events/domain/event_type.dart';
import 'package:squadra_csi/features/events/domain/venue.dart';

const _venue = Venue(id: 'v1', name: 'Comunale', address: 'Via Roma 1');

void main() {
  test("calcola l'orario di ritrovo", () {
    final draft = EventDraft(
      type: EventType.match,
      startsAt: DateTime(2026, 12, 6, 15),
      venue: _venue,
      meetingBefore: const Duration(minutes: 45),
    );

    expect(draft.meetingAt, DateTime(2026, 12, 6, 14, 15));
  });

  test('senza ritrovo restituisce null', () {
    final draft = EventDraft(
      type: EventType.training,
      startsAt: DateTime(2026, 12, 1, 20, 30),
      venue: _venue,
    );

    expect(draft.meetingAt, isNull);
  });

  test('withStart mantiene il ritrovo con la nuova data', () {
    final draft = EventDraft(
      type: EventType.training,
      startsAt: DateTime(2026, 12, 1, 20, 30),
      venue: _venue,
      meetingBefore: const Duration(minutes: 15),
    ).withStart(DateTime(2026, 12, 3, 20, 30));

    expect(draft.meetingAt, DateTime(2026, 12, 3, 20, 15));
  });
}
