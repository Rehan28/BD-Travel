import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingType { flight, hotel, package }
enum BookingStatus { pending, confirmed, cancelled, completed }

class Booking {
  final String id;
  final String userId;
  final BookingType type;
  final String itemId;
  final String itemName;
  final DateTime bookingDate;
  final DateTime startDate;
  final DateTime? endDate;
  final double totalPrice;
  final BookingStatus status;
  final Map<String, dynamic> details;

  Booking({
    required this.id,
    required this.userId,
    required this.type,
    required this.itemId,
    required this.itemName,
    required this.bookingDate,
    required this.startDate,
    this.endDate,
    required this.totalPrice,
    required this.status,
    required this.details,
  });

  factory Booking.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Booking(
      id: doc.id,
      userId: data['userId'] ?? '',
      type: BookingType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => BookingType.package,
      ),
      itemId: data['itemId'] ?? '',
      itemName: data['itemName'] ?? '',
      bookingDate: (data['bookingDate'] as Timestamp).toDate(),
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: data['endDate'] != null 
          ? (data['endDate'] as Timestamp).toDate() 
          : null,
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      status: BookingStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => BookingStatus.pending,
      ),
      details: Map<String, dynamic>.from(data['details'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'type': type.name,
      'itemId': itemId,
      'itemName': itemName,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'totalPrice': totalPrice,
      'status': status.name,
      'details': details,
    };
  }
}
