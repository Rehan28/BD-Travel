import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/models/flight_model.dart';
import '../../data/repositories/flights_repository.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../bookings/data/models/booking_model.dart';
import '../../../bookings/data/repositories/bookings_repository.dart';

class BDTravelColors {
  static const Color primary = Color(0xFF0D5F5F); // Deep Teal
  static const Color secondary = Color(0xFFD97E3A); // Warm Terracotta
  static const Color accentGreen = Color(0xFF27A77D); // Emerald Green
  static const Color accentGold = Color(0xFFF4A460); // Sandy Gold
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color mediumText = Color(0xFF666666);
  static const Color backgroundLight = Color(0xFFFAFAFA);

  static const LinearGradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD97E3A),
      Color(0xFFC46A2A),
    ],
  );
}

class FlightDetailScreen extends ConsumerStatefulWidget {
  final String flightId;

  const FlightDetailScreen({super.key, required this.flightId});

  @override
  ConsumerState<FlightDetailScreen> createState() => _FlightDetailScreenState();
}

class _FlightDetailScreenState extends ConsumerState<FlightDetailScreen> {
  bool _isPaying = false;

  String formatDateTime(DateTime dateTime) {
    // Convert to Bangladesh time and format
    final bdTime = dateTime.toUtc().add(const Duration(hours: 6));
    return DateFormat('dd MMM yyyy, hh:mm a').format(bdTime);
  }

  Future<void> _bookFlight(BuildContext context, Flight flight) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to book')),
      );
      return;
    }

    // DEMO CARD PAYMENT
    final paymentConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final cardNumberController = TextEditingController();
        final expiryController = TextEditingController();
        final cvvController = TextEditingController();

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Enter Card Details (Demo Payment)',
            style: TextStyle(
              color: BDTravelColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: cardNumberController,
                  decoration: InputDecoration(
                    labelText: 'Card Number',
                    labelStyle: const TextStyle(color: BDTravelColors.primary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: BDTravelColors.primary),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: BDTravelColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: expiryController,
                  decoration: InputDecoration(
                    labelText: 'Expiry (MM/YY)',
                    labelStyle: const TextStyle(color: BDTravelColors.primary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: BDTravelColors.primary),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: BDTravelColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                  keyboardType: TextInputType.datetime,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cvvController,
                  decoration: InputDecoration(
                    labelText: 'CVV',
                    labelStyle: const TextStyle(color: BDTravelColors.primary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: BDTravelColors.primary),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: BDTravelColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: BDTravelColors.backgroundLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: BDTravelColors.secondary.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Amount:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: BDTravelColors.mediumText,
                        ),
                      ),
                      Text(
                        '৳${flight.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: BDTravelColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: BDTravelColors.mediumText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BDTravelColors.secondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                if (cardNumberController.text.isEmpty ||
                    expiryController.text.isEmpty ||
                    cvvController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all card fields')),
                  );
                  return;
                }
                Navigator.pop(context, true);
              },
              child: const Text(
                'Pay',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (paymentConfirmed != true) return;

    setState(() => _isPaying = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isPaying = false);

    final booking = Booking(
      id: '',
      userId: user.uid,
      type: BookingType.flight,
      itemId: flight.id,
      itemName: '${flight.airline} - ${flight.flightNumber}',
      bookingDate: DateTime.now(),
      startDate: flight.departureTime,
      endDate: flight.arrivalTime!,
      totalPrice: flight.price,
      status: BookingStatus.confirmed,
      details: {
        'cabinClass': flight.cabinClass,
        'aircraftType': flight.aircraftType,
      },
    );

    try {
      await ref.read(bookingsRepositoryProvider).createBooking(booking);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed! Payment successful!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final flightAsync = ref.watch(flightByIdProvider(widget.flightId));

    return Scaffold(
      body: flightAsync.when(
        data: (flight) {
          if (flight == null) return const Center(child: Text('Flight not found'));

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: BDTravelColors.primary,
                expandedHeight: 250,
                pinned: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go('/flights');
                    }
                  },
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    '${flight.airline} - ${flight.flightNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          BDTravelColors.primary,
                          BDTravelColors.accentGreen,
                        ],
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.flight,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Route',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: BDTravelColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: BDTravelColors.backgroundLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: BDTravelColors.primary.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${flight.departureCity} → ${flight.arrivalCity}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: BDTravelColors.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Departure: ${formatDateTime(flight.departureTime)}',
                              style: TextStyle(
                                color: BDTravelColors.mediumText,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Arrival: ${formatDateTime(flight.arrivalTime!)}',
                              style: TextStyle(
                                color: BDTravelColors.mediumText,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Flight Details',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: BDTravelColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: BDTravelColors.backgroundLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: BDTravelColors.primary.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Cabin Class:',
                                  style: TextStyle(
                                    color: BDTravelColors.mediumText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: BDTravelColors.accentGreen.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    flight.cabinClass,
                                    style: const TextStyle(
                                      color: BDTravelColors.accentGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Aircraft:',
                                  style: TextStyle(
                                    color: BDTravelColors.mediumText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  flight.aircraftType,
                                  style: const TextStyle(
                                    color: BDTravelColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Available Seats:',
                                  style: TextStyle(
                                    color: BDTravelColors.mediumText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${flight.availableSeats}',
                                  style: const TextStyle(
                                    color: BDTravelColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: BDTravelColors.premiumGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: BDTravelColors.secondary.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Price',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '৳${flight.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: _isPaying
                            ? Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: BDTravelColors.secondary.withOpacity(0.5),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        )
                            : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BDTravelColors.secondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                          ),
                          onPressed: () => _bookFlight(context, flight),
                          child: const Text(
                            'Book & Pay (Demo)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              BDTravelColors.primary,
            ),
          ),
        ),
        error: (error, stack) => Center(
          child: Text(
            'Error: $error',
            style: TextStyle(color: BDTravelColors.mediumText),
          ),
        ),
      ),
    );
  }
}
