import 'package:cloud_firestore/cloud_firestore.dart';

class Flight {
  final String id;
  final String airline;
  final String flightNumber;
  final String departureCity;
  final String arrivalCity;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final double price;
  final String cabinClass;
  final int availableSeats;
  final String aircraftType;

  Flight({
    required this.id,
    required this.airline,
    required this.flightNumber,
    required this.departureCity,
    required this.arrivalCity,
    required this.departureTime,
    required this.arrivalTime,
    required this.price,
    required this.cabinClass,
    required this.availableSeats,
    required this.aircraftType,
  });

  Duration get duration => arrivalTime.difference(departureTime);

  factory Flight.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Flight(
      id: doc.id,
      airline: data['airline'] ?? '',
      flightNumber: data['flightNumber'] ?? '',
      departureCity: data['departureCity'] ?? '',
      arrivalCity: data['arrivalCity'] ?? '',
      departureTime: (data['departureTime'] as Timestamp).toDate(),
      arrivalTime: (data['arrivalTime'] as Timestamp).toDate(),
      price: (data['price'] ?? 0).toDouble(),
      cabinClass: data['cabinClass'] ?? 'Economy',
      availableSeats: data['availableSeats'] ?? 0,
      aircraftType: data['aircraftType'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'airline': airline,
      'flightNumber': flightNumber,
      'departureCity': departureCity,
      'arrivalCity': arrivalCity,
      'departureTime': Timestamp.fromDate(departureTime),
      'arrivalTime': Timestamp.fromDate(arrivalTime),
      'price': price,
      'cabinClass': cabinClass,
      'availableSeats': availableSeats,
      'aircraftType': aircraftType,
    };
  }
}
