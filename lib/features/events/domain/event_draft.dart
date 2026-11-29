import 'package:squadra_csi/features/events/domain/event_type.dart';
import 'package:squadra_csi/features/events/domain/venue.dart';

class EventDraft {
  const EventDraft({
    required this.type,
    required this.startsAt,
    required this.venue,
    this.meetingBefore,
    this.opponent,
    this.isHome = true,
  });

  final EventType type;
  final DateTime startsAt;
  final Venue venue;
  final Duration? meetingBefore;
  final String? opponent;
  final bool isHome;

  DateTime? get meetingAt {
    final offset = meetingBefore;
    return offset == null ? null : startsAt.subtract(offset);
  }

  EventDraft withStart(DateTime newStart) {
    return EventDraft(
      type: type,
      startsAt: newStart,
      venue: venue,
      meetingBefore: meetingBefore,
      opponent: opponent,
      isHome: isHome,
    );
  }
}
