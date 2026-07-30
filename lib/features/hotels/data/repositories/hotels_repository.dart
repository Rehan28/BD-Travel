import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hotel_model.dart';

// Repository provider
final hotelsRepositoryProvider = Provider<HotelsRepository>((ref) {
  return HotelsRepository();
});

class HotelsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'hotels';

  // Get all hotels
  Stream<List<Hotel>> getHotels() {
    return _firestore.collection(_collection).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Hotel.fromFirestore(doc)).toList(),
    );
  }

  // Get hotels by destination
  Stream<List<Hotel>> hotelsByDestination(String destination) {
    return _firestore
        .collection(_collection)
        .where('destination', isEqualTo: destination)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) => Hotel.fromFirestore(doc)).toList(),
    );
  }

  // Get single hotel by ID
  Stream<Hotel?> hotelById(String hotelId) {
    return _firestore.collection(_collection).doc(hotelId).snapshots().map(
          (doc) => doc.exists ? Hotel.fromFirestore(doc) : null,
    );
  }
}

// Stream provider for all hotels
final hotelsStreamProvider = StreamProvider<List<Hotel>>((ref) {
  final repository = ref.watch(hotelsRepositoryProvider);
  return repository.getHotels();
});

// Stream provider for hotels by destination
final hotelsByDestinationProvider =
StreamProvider.family<List<Hotel>, String>((ref, destination) {
  final repository = ref.watch(hotelsRepositoryProvider);
  return repository.hotelsByDestination(destination);
});

// Stream provider for single hotel by ID
final hotelByIdProvider = StreamProvider.family<Hotel?, String>((ref, hotelId) {
  final repository = ref.watch(hotelsRepositoryProvider);
  return repository.hotelById(hotelId);
});
