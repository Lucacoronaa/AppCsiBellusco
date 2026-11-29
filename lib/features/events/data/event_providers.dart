import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:squadra_csi/features/events/data/firestore_event_repository.dart';
import 'package:squadra_csi/features/events/data/firestore_venue_repository.dart';
import 'package:squadra_csi/features/events/domain/event_repository.dart';
import 'package:squadra_csi/features/events/domain/venue_repository.dart';

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return FirestoreEventRepository(FirebaseFirestore.instance);
});

final venueRepositoryProvider = Provider<VenueRepository>((ref) {
  return FirestoreVenueRepository(FirebaseFirestore.instance);
});
