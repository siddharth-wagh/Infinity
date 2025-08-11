// Stubbed in UI-only mode
import 'package:hooks_riverpod/hooks_riverpod.dart';

class AuthService {

  // Auth state changes stream
  Stream<dynamic> get authStateChanges => const Stream.empty();

  // Get current user
  dynamic get currentUser => null;

  // Sign in with email and password
  Future<void> signInWithEmailAndPassword(String email, String password) async {}

  // Register with email and password
  Future<void> registerWithEmailAndPassword(String email, String password) async {}

  // Sign out
  Future<void> signOut() async {}

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {}

  // Update user profile
  Future<void> updateProfile({String? displayName, String? photoURL}) async {}

  // Change password
  Future<void> changePassword(String newPassword) async {}

  // Delete user account
  Future<void> deleteAccount() async {}
}

// Provider for AuthService
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Provider for auth state changes
final authStateProvider = StreamProvider<dynamic>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Provider for current user
final currentUserProvider = Provider<dynamic>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user,
    loading: () => null,
    error: (_, __) => null,
  );
});