import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:squadra_csi/features/events/domain/event_draft.dart';
import 'package:squadra_csi/features/events/domain/event_failure.dart';
import 'package:squadra_csi/features/events/domain/event_repository.dart';
import 'package:squadra_csi/features/events/domain/event_type.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';

class FirestoreEventRepository implements EventRepository {
  FirestoreEventRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _events(String teamId) =>
      _firestore.collection('teams').doc(teamId).collection('events');

  @override
  Stream<List<TeamEvent>> watchUpcomingEvents({
    required String teamId,
    required DateTime from,
  }) {
    return _events(teamId)
        .where('startsAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .orderBy('startsAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_toEvent).toList());
  }

  @override
  Future<void> createEvents({
    required String teamId,
    required String createdBy,
    required List<EventDraft> drafts,
  }) async {
    if (drafts.isEmpty) {
      return;
    }

    final collection = _events(teamId);
    final seriesId = drafts.length > 1 ? collection.doc().id : null;
    final batch = _firestore.batch();

    for (final draft in drafts) {
      batch.set(
        collection.doc(),
        _toData(draft, createdBy: createdBy, seriesId: seriesId),
      );
    }

    try {
      await batch.commit();
    } on FirebaseException {
      throw const UnknownEventFailure();
    }
  }

  @override
  Future<void> deleteEvent({
    required String teamId,
    required String eventId,
  }) async {
    try {
      await _events(teamId).doc(eventId).delete();
    } on FirebaseException {
      throw const UnknownEventFailure();
    }
  }

  Map<String, dynamic> _toData(
    EventDraft draft, {
    required String createdBy,
    required String? seriesId,
  }) {
    final meetingAt = draft.meetingAt;
    return {
      'type': draft.type.name,
      'startsAt': Timestamp.fromDate(draft.startsAt),
      'meetingAt': meetingAt == null ? null : Timestamp.fromDate(meetingAt),
      'venueName': draft.venue.name,
      'venueAddress': draft.venue.address,
      'opponent': draft.opponent?.trim(),
      'isHome': draft.isHome,
      'seriesId': seriesId,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  TeamEvent _toEvent(QueryDocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    final meetingAt = data['meetingAt'] as Timestamp?;
    return TeamEvent(
      id: snapshot.id,
      type: EventType.values.byName(data['type'] as String),
      startsAt: (data['startsAt'] as Timestamp).toDate(),
      meetingAt: meetingAt?.toDate(),
      venueName: data['venueName'] as String,
      venueAddress: data['venueAddress'] as String,
      createdBy: data['createdBy'] as String,
      opponent: data['opponent'] as String?,
      isHome: data['isHome'] as bool? ?? true,
      seriesId: data['seriesId'] as String?,
    );
  }
}
