import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/features/events/data/firestore_event_repository.dart';
import 'package:squadra_csi/features/events/domain/event_draft.dart';
import 'package:squadra_csi/features/events/domain/event_type.dart';
import 'package:squadra_csi/features/events/domain/venue.dart';

const _teamId = 'team-1';
const _venue = Venue(id: 'v1', name: 'Comunale', address: 'Via Roma 1');

EventDraft _training(DateTime startsAt) {
  return EventDraft(
    type: EventType.training,
    startsAt: startsAt,
    venue: _venue,
    meetingBefore: const Duration(minutes: 15),
  );
}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreEventRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreEventRepository(firestore);
  });

  test('salva un evento singolo senza seriesId', () async {
    await repository.createEvents(
      teamId: _teamId,
      createdBy: 'u1',
      drafts: [_training(DateTime(2026, 12, 1, 20, 30))],
    );

    final events = await repository
        .watchUpcomingEvents(teamId: _teamId, from: DateTime(2026, 11))
        .first;

    expect(events, hasLength(1));
    expect(events.single.seriesId, isNull);
    expect(events.single.venueAddress, 'Via Roma 1');
    expect(events.single.meetingAt, DateTime(2026, 12, 1, 20, 15));
  });

  test('una serie condivide lo stesso seriesId', () async {
    await repository.createEvents(
      teamId: _teamId,
      createdBy: 'u1',
      drafts: [
        _training(DateTime(2026, 12, 1, 20, 30)),
        _training(DateTime(2026, 12, 3, 20, 30)),
      ],
    );

    final events = await repository
        .watchUpcomingEvents(teamId: _teamId, from: DateTime(2026, 11))
        .first;

    expect(events, hasLength(2));
    expect(events.first.seriesId, isNotNull);
    expect(events.first.seriesId, events.last.seriesId);
  });

  test('mostra solo gli eventi futuri, in ordine di data', () async {
    await repository.createEvents(
      teamId: _teamId,
      createdBy: 'u1',
      drafts: [
        _training(DateTime(2026, 12, 10, 20, 30)),
        _training(DateTime(2026, 11, 1, 20, 30)),
        _training(DateTime(2026, 12, 3, 20, 30)),
      ],
    );

    final events = await repository
        .watchUpcomingEvents(teamId: _teamId, from: DateTime(2026, 12))
        .first;

    expect(events.map((event) => event.startsAt).toList(), [
      DateTime(2026, 12, 3, 20, 30),
      DateTime(2026, 12, 10, 20, 30),
    ]);
  });

  test('cancella un evento', () async {
    await repository.createEvents(
      teamId: _teamId,
      createdBy: 'u1',
      drafts: [_training(DateTime(2026, 12, 1, 20, 30))],
    );
    final events = await repository
        .watchUpcomingEvents(teamId: _teamId, from: DateTime(2026, 11))
        .first;

    await repository.deleteEvent(teamId: _teamId, eventId: events.single.id);

    final remaining = await repository
        .watchUpcomingEvents(teamId: _teamId, from: DateTime(2026, 11))
        .first;
    expect(remaining, isEmpty);
  });
}
