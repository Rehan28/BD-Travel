import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/destination_model.dart';

final destinationsRepositoryProvider = Provider<DestinationsRepository>((ref) {
  return DestinationsRepository();
});

class DestinationsRepository {
  final _firestore = FirebaseFirestore.instance;
  final _collection = 'destinations';

  Stream<List<Destination>> getDestinations() {
    return _firestore.collection(_collection).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Destination.fromFirestore(doc)).toList(),
    );
  }

  Future<Destination?> getDestinationById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) return Destination.fromFirestore(doc);
    return null;
  }
}

final destinationsStreamProvider = StreamProvider<List<Destination>>((ref) {
  return ref.watch(destinationsRepositoryProvider).getDestinations();
});

final destinationByIdProvider = FutureProvider.family<Destination?, String>((ref, id) {
  return ref.watch(destinationsRepositoryProvider).getDestinationById(id);
});
