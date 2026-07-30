import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/hotels_repository.dart';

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

class HotelsScreen extends ConsumerWidget {
  const HotelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotelsAsync = ref.watch(hotelsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: BDTravelColors.primary,
        elevation: 0,
        title: const Text(
          'Hotels',
          style: TextStyle(
            fontSize: 22,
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
      body: hotelsAsync.when(
        data: (hotels) {
          if (hotels.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hotel_outlined, size: 64, color: BDTravelColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'No hotels available',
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
            itemCount: hotels.length,
            itemBuilder: (context, index) {
              final hotel = hotels[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  onTap: () => context.go('/hotels/${hotel.id}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                          color: Colors.grey[300],
                        ),
                        child: hotel.imageUrl != null && hotel.imageUrl!.isNotEmpty
                            ? Image.network(
                          hotel.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                Icons.broken_image,
                                size: 60,
                                color: BDTravelColors.primary,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  BDTravelColors.primary,
                                ),
                              ),
                            );
                          },
                        )
                            : Center(
                          child: Icon(
                            Icons.hotel,
                            size: 60,
                            color: BDTravelColors.primary,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    hotel.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: BDTravelColors.darkText,
                                    ),
                                  ),
                                ),
                                Row(
                                  children: List.generate(
                                    hotel.rating.round(),
                                        (index) => const Icon(
                                      Icons.star,
                                      size: 16,
                                      color: BDTravelColors.accentGold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: BDTravelColors.secondary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    hotel.address,
                                    style: TextStyle(
                                      color: BDTravelColors.mediumText,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 16,
                                      color: BDTravelColors.accentGold,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${hotel.rating} (${hotel.reviewCount})',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: BDTravelColors.mediumText,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '৳${(hotel.pricePerNight * 120).toStringAsFixed(0)}/night',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: BDTravelColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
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
            style: TextStyle(
              color: BDTravelColors.mediumText,
            ),
          ),
        ),
      ),
    );
  }
}
