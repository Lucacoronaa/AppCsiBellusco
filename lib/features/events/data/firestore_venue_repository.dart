import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:squadra_csi/features/events/domain/event_failure.dart';
import 'package:squadra_csi/features/events/domain/venue.dart';
import 'package:squadra_csi/features/events/domain/venue_repository.dart';

class FirestoreVenueRepository implements VenueRepository {
  FirestoreVenueRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _venues(String teamId) =>
      _firestore.collection('teams').doc(teamId).collection('venues');

  @override
  Stream<List<Venue>> watchVenues(String teamId) {
    return _venues(teamId)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_toVenue).toList());
  }

  @override
  Future<Venue> addVenue({
    required String teamId,
    required String name,
    required String address,
  }) async {
    final ref = _venues(teamId).doc();
    final venue = Venue(id: ref.id, name: name.trim(), address: address.trim());

    try {
      await ref.set({'name': venue.name, 'address': venue.address});
    } on FirebaseException {
      throw const UnknownEventFailure();
    }
    return venue;
  }

  Venue _toVenue(QueryDocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    return Venue(
      id: snapshot.id,
      name: data['name'] as String,
      address: data['address'] as String,
    );
  }
}
