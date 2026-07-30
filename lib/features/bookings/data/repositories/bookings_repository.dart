import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/booking_model.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository();
});

class BookingsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'bookings';

  Stream<List<Booking>> getUserBookings(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('bookingDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Booking.fromFirestore(doc))
            .toList());
  }

  Future<Booking?> getBookingById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return Booking.fromFirestore(doc);
    }
    return null;
  }

  Future<String> createBooking(Booking booking) async {
    final docRef = await _firestore
        .collection(_collection)
        .add(booking.toFirestore());
    return docRef.id;
  }

  Future<void> updateBookingStatus(String id, BookingStatus status) async {
    await _firestore.collection(_collection).doc(id).update({
      'status': status.name,
    });
  }

  Future<void> cancelBooking(String id) async {
    await updateBookingStatus(id, BookingStatus.cancelled);
  }
}

final userBookingsStreamProvider = 
    StreamProvider.family<List<Booking>, String>((ref, userId) {
  final repository = ref.watch(bookingsRepositoryProvider);
  return repository.getUserBookings(userId);
});

final bookingByIdProvider = 
    FutureProvider.family<Booking?, String>((ref, id) async {
  final repository = ref.watch(bookingsRepositoryProvider);
  return await repository.getBookingById(id);
});
