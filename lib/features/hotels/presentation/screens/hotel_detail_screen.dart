import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../data/models/hotel_model.dart';
import '../../data/repositories/hotels_repository.dart';
import '../../../bookings/data/models/booking_model.dart';
import '../../../bookings/data/repositories/bookings_repository.dart';

class BDTravelColors {
  static const Color primary = Color(0xFF0D5F5F); // Deep Teal
  static const Color secondary = Color(0xFFD97E3A); // Warm Terracotta
  static const Color accentGreen = Color(0xFF27A77D); // Emerald Green
  static const Color accent = Color(0xFF8B4513); // Rich Brown
  static const Color accentGold = Color(0xFFF4A460); // Sandy Gold
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color mediumText = Color(0xFF666666);
  static const Color backgroundLight = Color(0xFFFAFAFA);
}

class HotelDetailScreen extends ConsumerStatefulWidget {
  final String hotelId;

  const HotelDetailScreen({super.key, required this.hotelId});

  @override
  ConsumerState<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends ConsumerState<HotelDetailScreen> {
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  bool _isPaying = false;

  Future<void> _bookHotel(BuildContext context, Hotel hotel) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to book')),
      );
      return;
    }

    if (_checkInDate == null || _checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select check-in and check-out dates')),
      );
      return;
    }

    final nights = _checkOutDate!.difference(_checkInDate!).inDays;
    final totalPrice = hotel.pricePerNight * nights;

    final paymentConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final cardNumberController = TextEditingController();
        final expiryController = TextEditingController();
        final cvvController = TextEditingController();

        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Enter Card Details',
            style: TextStyle(
              color: BDTravelColors.darkText,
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
                    labelStyle: TextStyle(color: BDTravelColors.mediumText),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: BDTravelColors.primary),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: BDTravelColors.secondary,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: expiryController,
                  decoration: InputDecoration(
                    labelText: 'Expiry (MM/YY)',
                    labelStyle: TextStyle(color: BDTravelColors.mediumText),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: BDTravelColors.primary),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: BDTravelColors.secondary,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.datetime,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: cvvController,
                  decoration: InputDecoration(
                    labelText: 'CVV',
                    labelStyle: TextStyle(color: BDTravelColors.mediumText),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: BDTravelColors.primary),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: BDTravelColors.secondary,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                Text(
                  'Amount: ৳${(totalPrice * 120).toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: BDTravelColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: BDTravelColors.mediumText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BDTravelColors.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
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
              child: const Text('Pay'),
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
      type: BookingType.hotel,
      itemId: hotel.id,
      itemName: hotel.name,
      bookingDate: DateTime.now(),
      startDate: _checkInDate!,
      endDate: _checkOutDate!, // Added required semicolon after endDate
      totalPrice: totalPrice,
      status: BookingStatus.confirmed,
      details: {
        'nights': nights,
        'pricePerNight': hotel.pricePerNight,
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
    final hotelAsync = ref.watch(hotelByIdProvider(widget.hotelId));

    return Scaffold(
      body: hotelAsync.when(
        data: (hotel) {
          if (hotel == null) {
            return const Center(child: Text('Hotel not found'));
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: BDTravelColors.primary,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go('/hotels');
                    }
                  },
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    hotel.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(Icons.hotel, size: 100, color: Colors.grey),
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
                      Row(
                        children: List.generate(
                          hotel.rating.round(),
                              (index) => const Icon(
                            Icons.star,
                            color: BDTravelColors.accentGold,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 20,
                            color: BDTravelColors.secondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hotel.address,
                              style: TextStyle(
                                color: BDTravelColors.darkText,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '৳${(hotel.pricePerNight * 120).toStringAsFixed(0)}/night',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: BDTravelColors.secondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: BDTravelColors.primary,
                                        side: BorderSide(
                                          color: BDTravelColors.primary,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final date = await showDatePicker(
                                          context: context,
                                          initialDate: DateTime.now(),
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime.now()
                                              .add(const Duration(days: 365)),
                                        );
                                        if (date != null) {
                                          setState(() => _checkInDate = date);
                                        }
                                      },
                                      icon: const Icon(Icons.calendar_today),
                                      label: Text(
                                        _checkInDate == null
                                            ? 'Check-in'
                                            : 'In: ${_checkInDate!.month}/${_checkInDate!.day}',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: BDTravelColors.primary,
                                        side: BorderSide(
                                          color: BDTravelColors.primary,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final date = await showDatePicker(
                                          context: context,
                                          initialDate: _checkInDate?.add(
                                            const Duration(days: 1),
                                          ) ??
                                              DateTime.now()
                                                  .add(const Duration(days: 1)),
                                          firstDate: _checkInDate ?? DateTime.now(),
                                          lastDate: DateTime.now()
                                              .add(const Duration(days: 365)),
                                        );
                                        if (date != null) {
                                          setState(() => _checkOutDate = date);
                                        }
                                      },
                                      icon: const Icon(Icons.calendar_today),
                                      label: Text(
                                        _checkOutDate == null
                                            ? 'Check-out'
                                            : 'Out: ${_checkOutDate!.month}/${_checkOutDate!.day}',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: _isPaying
                                    ? Center(
                                  child: CircularProgressIndicator(
                                    valueColor:
                                    AlwaysStoppedAnimation<Color>(
                                      BDTravelColors.primary,
                                    ),
                                  ),
                                )
                                    : ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: BDTravelColors.secondary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () => _bookHotel(context, hotel),
                                  child: const Text(
                                    'Book & Pay',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
