import 'dart:async';

import 'package:squadra_csi/features/events/domain/event_draft.dart';
import 'package:squadra_csi/features/events/domain/event_repository.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';

class FakeEventRepository implements EventRepository {
  FakeEventRepository({List<TeamEvent> events = const []})
    : _events = [...events];

  final List<TeamEvent> _events;
  final _controller = StreamController<List<TeamEvent>>.broadcast();

  List<TeamEvent> get events => List.unmodifiable(_events);

  @override
  Stream<List<TeamEvent>> watchUpcomingEvents({
    required String teamId,
    required DateTime from,
  }) async* {
    yield events;
    yield* _controller.stream;
  }

  @override
  Future<void> createEvents({
    required String teamId,
    required String createdBy,
    required List<EventDraft> drafts,
  }) async {
    for (final draft in drafts) {
      _events.add(
        TeamEvent(
          id: 'event-${_events.length + 1}',
          type: draft.type,
          startsAt: draft.startsAt,
          meetingAt: draft.meetingAt,
          venueName: draft.venue.name,
          venueAddress: draft.venue.address,
          createdBy: createdBy,
          opponent: draft.opponent,
          isHome: draft.isHome,
        ),
      );
    }
    _controller.add(events);
  }

  @override
  Future<void> deleteEvent({
    required String teamId,
    required String eventId,
  }) async {
    _events.removeWhere((event) => event.id == eventId);
    _controller.add(events);
  }
}
