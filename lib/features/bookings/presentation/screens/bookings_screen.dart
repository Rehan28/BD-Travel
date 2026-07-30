import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../data/repositories/bookings_repository.dart';
import '../../data/models/booking_model.dart';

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

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          backgroundColor: BDTravelColors.primary,
        ),
        body: const Center(
          child: Text('Please sign in to view bookings'),
        ),
      );
    }

    final bookingsAsync = ref.watch(userBookingsStreamProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: BDTravelColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/'); // fallback route if stack is empty
            }
          },
        ),
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          if (bookings.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_outline, size: 64),
                  SizedBox(height: 16),
                  Text('No bookings yet'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final dateFormat = DateFormat('MMM dd, yyyy');

              late IconData icon;
              late Color color;

              switch (booking.type) {
                case BookingType.flight:
                  icon = Icons.flight;
                  color = BDTravelColors.primary;
                  break;
                case BookingType.hotel:
                  icon = Icons.hotel;
                  color = BDTravelColors.secondary;
                  break;
                case BookingType.package:
                  icon = Icons.card_travel;
                  color = BDTravelColors.accentGreen;
                  break;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  onTap: () => context.go('/bookings/${booking.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(icon, color: color),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking.itemName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: BDTravelColors.darkText,
                                    ),
                                  ),
                                  Text(
                                    booking.type.name.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(booking.status)
                                    .withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                booking.status.name.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _getStatusColor(booking.status),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 16, color: BDTravelColors.mediumText),
                            const SizedBox(width: 8),
                            Text(
                              dateFormat.format(booking.startDate),
                              style: const TextStyle(color: BDTravelColors.mediumText),
                            ),
                            if (booking.endDate != null) ...[
                              const Text(' - ', style: TextStyle(color: BDTravelColors.mediumText)),
                              Text(
                                dateFormat.format(booking.endDate!),
                                style: const TextStyle(color: BDTravelColors.mediumText),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Booked on ${dateFormat.format(booking.bookingDate)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: BDTravelColors.mediumText,
                              ),
                            ),
                            Text(
                              '৳${(booking.totalPrice * 120).toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: BDTravelColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return BDTravelColors.accentGold;
      case BookingStatus.confirmed:
        return BDTravelColors.accentGreen;
      case BookingStatus.cancelled:
        return Colors.red;
      case BookingStatus.completed:
        return BDTravelColors.primary;
    }
  }
}
