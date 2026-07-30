import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/flight_model.dart';

final flightsRepositoryProvider = Provider<FlightsRepository>((ref) {
  return FlightsRepository();
});

class FlightsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'flights';

  Stream<List<Flight>> getFlights() {
    return _firestore
        .collection(_collection)
        .orderBy('departureTime')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Flight.fromFirestore(doc)).toList());
  }

  Stream<List<Flight>> searchFlights({
    required String departureCity,
    required String arrivalCity,
    required DateTime date,
  }) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection(_collection)
        .where('departureCity', isEqualTo: departureCity)
        .where('arrivalCity', isEqualTo: arrivalCity)
        .where('departureTime', isGreaterThanOrEqualTo: startOfDay)
        .where('departureTime', isLessThan: endOfDay)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Flight.fromFirestore(doc)).toList());
  }

  Stream<List<Flight>> flightsByDestination(String destination) {
    return _firestore
        .collection(_collection)
        .where('arrivalCity', isEqualTo: destination)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Flight.fromFirestore(doc)).toList());
  }

  Future<void> addFlight(Flight flight) async {
    await _firestore.collection(_collection).add(flight.toFirestore());
  }
}

// Providers
final flightsStreamProvider = StreamProvider<List<Flight>>((ref) {
  final repository = ref.watch(flightsRepositoryProvider);
  return repository.getFlights();
});

final flightsByDestinationProvider =
StreamProvider.family<List<Flight>, String>((ref, destination) {
  final repository = ref.watch(flightsRepositoryProvider);
  return repository.flightsByDestination(destination);
});

final flightByIdProvider = FutureProvider.family<Flight?, String>((ref, id) async {
  final repository = ref.watch(flightsRepositoryProvider);
  final doc = await FirebaseFirestore.instance.collection('flights').doc(id).get();
  if (doc.exists) return Flight.fromFirestore(doc);
  return null;
});

