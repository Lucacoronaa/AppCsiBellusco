import 'dart:async';

import 'package:squadra_csi/features/events/domain/venue.dart';
import 'package:squadra_csi/features/events/domain/venue_repository.dart';

class FakeVenueRepository implements VenueRepository {
  FakeVenueRepository({List<Venue> venues = const []}) : _venues = [...venues];

  final List<Venue> _venues;
  final _controller = StreamController<List<Venue>>.broadcast();

  @override
  Stream<List<Venue>> watchVenues(String teamId) async* {
    yield List.unmodifiable(_venues);
    yield* _controller.stream;
  }

  @override
  Future<Venue> addVenue({
    required String teamId,
    required String name,
    required String address,
  }) async {
    final venue = Venue(
      id: 'venue-${_venues.length + 1}',
      name: name.trim(),
      address: address.trim(),
    );
    _venues.add(venue);
    _controller.add(List.unmodifiable(_venues));
    return venue;
  }
}
