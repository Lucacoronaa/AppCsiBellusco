import 'package:squadra_csi/features/events/domain/event_type.dart';

class TeamEvent {
  const TeamEvent({
    required this.id,
    required this.type,
    required this.startsAt,
    required this.venueName,
    required this.venueAddress,
    required this.createdBy,
    this.meetingAt,
    this.opponent,
    this.isHome = true,
    this.seriesId,
  });

  final String id;
  final EventType type;
  final DateTime startsAt;
  final DateTime? meetingAt;
  final String venueName;
  final String venueAddress;
  final String createdBy;
  final String? opponent;
  final bool isHome;
  final String? seriesId;

  bool get isMatch => type == EventType.match;
}
