import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:squadra_csi/features/events/data/event_providers.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';
import 'package:squadra_csi/features/events/domain/venue.dart';
import 'package:squadra_csi/features/team/presentation/team_providers.dart';

final upcomingEventsProvider = StreamProvider<List<TeamEvent>>((ref) {
  final team = ref.watch(currentTeamProvider).value;
  if (team == null) {
    return Stream.value(const []);
  }
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return ref
      .watch(eventRepositoryProvider)
      .watchUpcomingEvents(teamId: team.id, from: today);
});

final venuesProvider = StreamProvider<List<Venue>>((ref) {
  final team = ref.watch(currentTeamProvider).value;
  if (team == null) {
    return Stream.value(const []);
  }
  return ref.watch(venueRepositoryProvider).watchVenues(team.id);
});
