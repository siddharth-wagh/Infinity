import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../config.dart';
import '../data/providers.dart';

class AuthService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Auth state changes stream
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  // Sign in with email and password
  Future<AuthResponse> signInWithEmailAndPassword(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      throw Exception('Sign in failed: $e');
    }
  }

  // Register with email and password
  Future<AuthResponse> registerWithEmailAndPassword({
    required String email, 
    required String password,
    String? displayName,
    String? phone,
    String? address,
  }) async {
    try {
      print('AUTH: Registering user with email: $email');
      
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'display_name': displayName,
          'phone': phone,
          'address': address,
        },
      );
      
      print('AUTH: SignUp response - User: ${response.user?.id}, Session: ${response.session != null}');
      
      return response;
    } catch (e) {
      print('AUTH: Registration error: $e');
      throw Exception('Registration failed: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      print('AUTH: Starting sign out process...');
      
      // Clear any cached data first
      print('AUTH: Clearing cached data...');
      
      // Sign out from Supabase
      await _supabase.auth.signOut();
      print('AUTH: Supabase signOut completed');
      
      // Force a small delay to ensure the auth state change propagates
      await Future.delayed(const Duration(milliseconds: 100));
      
      print('AUTH: Sign out process completed');
    } catch (e) {
      print('AUTH: Sign out error: $e');
      throw Exception('Sign out failed: $e');
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Password reset failed: $e');
    }
  }

  // Update user profile
  Future<UserResponse> updateProfile({
    String? displayName, 
    String? photoURL,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (displayName != null) updates['display_name'] = displayName;
      if (photoURL != null) updates['avatar_url'] = photoURL;
      
      final response = await _supabase.auth.updateUser(
        UserAttributes(data: updates),
      );
      return response;
    } catch (e) {
      throw Exception('Profile update failed: $e');
    }
  }

  // Change password
  Future<UserResponse> changePassword(String newPassword) async {
    try {
      final response = await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return response;
    } catch (e) {
      throw Exception('Password change failed: $e');
    }
  }

  // Delete user account
  Future<void> deleteAccount() async {
    try {
      // Note: This requires admin privileges or special setup
      // For now, we'll just sign out the user
      await signOut();
    } catch (e) {
      throw Exception('Account deletion failed: $e');
    }
  }

  // Get user metadata
  Map<String, dynamic>? get userMetadata => currentUser?.userMetadata;

  // Get user display name
  String? get displayName => 
      currentUser?.userMetadata?['display_name'] ?? 
      currentUser?.email?.split('@').first;

  // Fetch MFD profile for current user
  Future<Map<String, dynamic>?> fetchMfdProfile() async {
    try {
      if (!isAuthenticated) return null;
      
      final response = await _supabase
          .from('mfds')
          .select('*')
          .eq('user_id', currentUser!.id)
          .single();
      
      return response;
    } catch (e) {
      print('Error fetching MFD profile: $e');
      return null;
    }
  }

  // Create MFD profile after email confirmation
  Future<void> createMfdProfile({
    required String name,
    String? phone,
    String? address,
  }) async {
    try {
      if (!isAuthenticated) {
        print('AUTH: Cannot create MFD profile - user not authenticated');
        throw Exception('User not authenticated');
      }
      
      print('AUTH: Creating MFD profile for user ${currentUser!.id}');
      print('AUTH: Name: $name, Email: ${currentUser!.email}');
      
      // Insert directly into mfds table
      await _supabase.from('mfds').insert({
        'user_id': currentUser!.id,
        'name': name,
        'email': currentUser!.email!,
        'phone': phone,
        'address': address,
        'is_active': true,
      });
      
      print('AUTH: MFD profile created successfully');
    } catch (e) {
      print('AUTH: MFD profile creation error: $e');
      
      // If it's a duplicate key error, that's okay - profile already exists
      if (e.toString().toLowerCase().contains('duplicate') || 
          e.toString().toLowerCase().contains('unique')) {
        print('AUTH: MFD profile already exists for this user');
        return; // Don't throw, just return successfully
      }
      
      throw Exception('MFD profile creation failed: $e');
    }
  }
}

// Provider for AuthService
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Provider for auth state changes
final authStateProvider = StreamProvider<AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Provider for current user
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (authState) => authState.session?.user,
    loading: () => null,
    error: (_, __) => null,
  );
});

// Provider for authentication status
final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user != null;
});

// Provider for user display name
final userDisplayNameProvider = Provider<String?>((ref) {
  final authService = ref.watch(authServiceProvider);
  
  // First try to get MFD profile name
  final mfdProfile = ref.watch(mfdProfileProvider);
  if (mfdProfile.hasValue && mfdProfile.value != null) {
    final mfdName = mfdProfile.value!['name'] as String?;
    if (mfdName != null && mfdName.isNotEmpty) {
      print('USER_DISPLAY_NAME: Using MFD profile name: $mfdName');
      return mfdName;
    }
  }
  
  // Fallback to auth service display name
  final authDisplayName = authService.displayName;
  print('USER_DISPLAY_NAME: Using auth display name: $authDisplayName');
  return authDisplayName;
});

// Note: mfdProfileProvider is now defined in data/providers.dart for better integration