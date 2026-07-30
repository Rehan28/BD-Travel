import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/auth/data/services/auth_service.dart';

// Provide a single instance of AuthService
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// Stream of the currently signed-in user
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Current user (returns null if not signed in)
final currentUserProvider = Provider<User?>((ref) {
  final asyncUser = ref.watch(authStateProvider);
  return asyncUser.value; // This will be null if the user is not signed in
});
