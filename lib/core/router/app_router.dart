import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Screens
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/destinations/presentation/screens/destinations_screen.dart';
import '../../features/destinations/presentation/screens/destination_detail_screen.dart';
import '../../features/hotels/presentation/screens/hotels_screen.dart';
import '../../features/hotels/presentation/screens/hotel_detail_screen.dart';
import '../../features/flights/presentation/screens/flights_screen.dart';
import '../../features/flights/presentation/screens/flight_detail_screen.dart';
import '../../features/bookings/presentation/screens/bookings_screen.dart';
import '../../features/bookings/presentation/screens/booking_detail_screen.dart';

// Providers
import '../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isLoginRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';

      // Redirect unauthenticated users to login
      if (!isLoggedIn && !isLoginRoute && state.matchedLocation != '/') {
        return '/login';
      }

      // Redirect logged-in users away from login/signup
      if (isLoggedIn && isLoginRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      // Home
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),

      // Authentication
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      // Destinations
      GoRoute(
        path: '/destinations',
        builder: (context, state) => const DestinationsScreen(),
      ),
      GoRoute(
        path: '/destinations/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DestinationDetailScreen(destinationId: id);
        },
      ),

      // Hotels
      GoRoute(
        path: '/hotels',
        builder: (context, state) => const HotelsScreen(),
      ),
      GoRoute(
        path: '/hotels/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return HotelDetailScreen(hotelId: id);
        },
      ),

      // Flights
      GoRoute(
        path: '/flights',
        builder: (context, state) => const FlightsScreen(),
      ),
      GoRoute(
        path: '/flights/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return FlightDetailScreen(flightId: id);
        },
      ),

      // Bookings
      GoRoute(
        path: '/bookings',
        builder: (context, state) => const BookingsScreen(),
      ),
      GoRoute(
        path: '/bookings/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BookingDetailScreen(bookingId: id);
        },
      ),
    ],
  );
});
