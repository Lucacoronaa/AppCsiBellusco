import 'package:squadra_csi/features/events/domain/venue.dart';

abstract interface class VenueRepository {
  Stream<List<Venue>> watchVenues(String teamId);

  Future<Venue> addVenue({
    required String teamId,
    required String name,
    required String address,
  });
}
