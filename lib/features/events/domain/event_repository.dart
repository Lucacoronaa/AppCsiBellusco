import 'package:squadra_csi/features/events/domain/event_draft.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';

abstract interface class EventRepository {
  Stream<List<TeamEvent>> watchUpcomingEvents({
    required String teamId,
    required DateTime from,
  });

  Future<void> createEvents({
    required String teamId,
    required String createdBy,
    required List<EventDraft> drafts,
  });

  Future<void> deleteEvent({required String teamId, required String eventId});
}
