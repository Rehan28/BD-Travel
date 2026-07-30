import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../data/repositories/flights_repository.dart';

class BDTravelColors {
  static const Color primary = Color(0xFF0D5F5F); // Deep Teal
  static const Color secondary = Color(0xFFD97E3A); // Warm Terracotta
  static const Color accentGreen = Color(0xFF27A77D); // Emerald Green
  static const Color accentGold = Color(0xFFF4A460); // Sandy Gold
  static const Color mediumText = Color(0xFF666666);
  static const Color backgroundLight = Color(0xFFFAFAFA);
}

class FlightsScreen extends ConsumerWidget {
  const FlightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flightsAsync = ref.watch(flightsStreamProvider);

    // Format date to Bangladeshi local style
    final dateFormatter = DateFormat('dd MMM yyyy, hh:mm a');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: BDTravelColors.primary,
        elevation: 0,
        title: const Text(
          'Flights',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: flightsAsync.when(
        data: (flights) {
          if (flights.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flight_outlined, size: 64, color: BDTravelColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'No flights available',
                    style: TextStyle(
                      fontSize: 16,
                      color: BDTravelColors.mediumText,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: flights.length,
            itemBuilder: (context, index) {
              final flight = flights[index];

              final departure = dateFormatter.format(flight.departureTime.toLocal());
              final arrival = dateFormatter.format(flight.arrivalTime.toLocal());

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                shadowColor: BDTravelColors.primary.withOpacity(0.2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.go('/flights/${flight.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${flight.airline} - ${flight.flightNumber}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: BDTravelColors.primary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.flight,
                              color: BDTravelColors.secondary,
                              size: 24,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${flight.departureCity} → ${flight.arrivalCity}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: BDTravelColors.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Departure:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: BDTravelColors.mediumText,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          departure,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: BDTravelColors.primary,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Arrival:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: BDTravelColors.mediumText,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          arrival,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: BDTravelColors.primary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Divider(
                          color: BDTravelColors.primary.withOpacity(0.1),
                          height: 16,
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '৳${flight.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: BDTravelColors.secondary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: BDTravelColors.accentGreen.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                flight.cabinClass,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: BDTravelColors.accentGreen,
                                ),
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
