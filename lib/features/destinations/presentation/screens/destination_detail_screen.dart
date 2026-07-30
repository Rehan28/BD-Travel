import '../../../hotels/data/repositories/hotels_repository.dart';
import '../../../flights/data/repositories/flights_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/destinations_repository.dart';
import '../../../hotels/data/repositories/hotels_repository.dart';
import '../../../flights/data/repositories/flights_repository.dart';

class DestinationDetailScreen extends ConsumerWidget {
  final String destinationId;
  const DestinationDetailScreen({super.key, required this.destinationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destinationAsync = ref.watch(destinationByIdProvider(destinationId));

    return Scaffold(
      body: destinationAsync.when(
        data: (destination) {
          if (destination == null) return const Center(child: Text("Not found"));

          final hotelsAsync = ref.watch(hotelsByDestinationProvider(destination.id));
          final flightsAsync = ref.watch(flightsByDestinationProvider(destination.name));

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 300,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(destination.name),
                  background: Image.network(destination.imageUrl, fit: BoxFit.cover),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(destination.country, style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 10),
                      Text(destination.description),
                      const SizedBox(height: 20),

                      Text("Highlights", style: Theme.of(context).textTheme.titleLarge),
                      Wrap(
                        spacing: 8,
                        children: destination.highlights.map((h) => Chip(label: Text(h))).toList(),
                      ),

                      const SizedBox(height: 25),
                      Text("Best Time to Visit:", style: Theme.of(context).textTheme.titleLarge),
                      Text(destination.bestTimeToVisit),

                      const SizedBox(height: 30),
                      Text("Hotels", style: Theme.of(context).textTheme.titleLarge),
                      hotelsAsync.when(
                        data: (hotels) => SizedBox(
                          height: 200,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: hotels.length,
                            itemBuilder: (_, i) {
                              final h = hotels[i];
                              return GestureDetector(
                                onTap: () => context.go('/hotels/${h.id}'),
                                child: Card(
                                  margin: const EdgeInsets.only(right: 16),
                                  child: SizedBox(
                                    width: 160,
                                    child: Column(
                                      children: [
                                        Expanded(child: Image.network(h.imageUrl, fit: BoxFit.cover)),
                                        Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Text(h.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (e, _) => Text("Error: $e"),
                      ),

                      const SizedBox(height: 30),
                      Text("Flights", style: Theme.of(context).textTheme.titleLarge),
                      flightsAsync.when(
                        data: (flights) => Column(
                          children: flights.map((f) => Card(
                            child: ListTile(
                              title: Text("${f.airline} (${f.flightNumber})"),
                              subtitle: Text("${f.departureCity} → ${f.arrivalCity}"),
                              trailing: Text("৳${f.price}"),
                              onTap: () => context.go('/flights/${f.id}'),
                            ),
                          )).toList(),
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (e, _) => Text("Error: $e"),
                      ),
                    ],
                  ),
                ),
              )
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
      ),
    );
  }
}
