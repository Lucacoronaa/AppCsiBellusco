import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/features/events/data/firestore_venue_repository.dart';

void main() {
  test('salva i campi e li restituisce in ordine alfabetico', () async {
    final repository = FirestoreVenueRepository(FakeFirebaseFirestore());

    await repository.addVenue(
      teamId: 'team-1',
      name: '  Oratorio  ',
      address: 'Via Dante 3',
    );
    await repository.addVenue(
      teamId: 'team-1',
      name: 'Comunale',
      address: 'Via Roma 1',
    );

    final venues = await repository.watchVenues('team-1').first;

    expect(venues.map((venue) => venue.name).toList(), [
      'Comunale',
      'Oratorio',
    ]);
  });
}
