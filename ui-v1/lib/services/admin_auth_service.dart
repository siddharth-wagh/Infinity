import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';

/// Admin Authentication Service for managing admin users and their permissions
class AdminAuthService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Admin sign in with email and password
  /// Verifies that the user is an active admin before allowing access
  Future<AuthResponse> adminSignIn(String email, String password) async {
    try {
      print('ADMIN_AUTH: Starting admin sign in for $email');
      
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Authentication failed');
      }
      
      // Verify admin status
      final isAdmin = await _verifyAdminStatus(response.user!.id);
      if (!isAdmin) {
        print('ADMIN_AUTH: User is not an admin, signing out');
        await _supabase.auth.signOut();
        throw Exception('NO SUCH MFD ADMIN FOUND WRONG CREDENTIALS');
      }
      
      print('ADMIN_AUTH: Admin sign in successful for ${response.user!.email}');
      return response;
    } catch (e) {
      print('ADMIN_AUTH: Sign in error: $e');
      throw Exception('Admin sign in failed: $e');
    }
  }

  /// Admin sign up - creates new admin user
  /// Only super admins can create new admins (enforced by RLS)
  Future<AuthResponse> adminSignUp({
    required String email,
    required String password,
    required String adminName,
    required String adminCompany,
    String? adminPhone,
    String adminRole = 'admin',
    String? signupCode,
  }) async {
    try {
      print('ADMIN_AUTH: Starting admin sign up for $email');
      
      // Verify signup code if required
      if (MfdAdminConfig.enableMfdAdminSystem && 
          MfdAdminConfig.mfdAdminSignupCode.isNotEmpty && 
          signupCode != MfdAdminConfig.mfdAdminSignupCode) {
        throw Exception('Invalid MFD admin signup code');
      }
      
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'display_name': adminName,
          'admin_role': adminRole,
        },
      );

      if (response.user != null) {
        print('ADMIN_AUTH: Creating admin profile for ${response.user!.id}');
        
        // Create admin profile
        await _createAdminProfile(
          userId: response.user!.id,
          adminName: adminName,
          adminEmail: email,
          adminCompany: adminCompany,
          adminPhone: adminPhone,
          adminRole: adminRole,
        );
        
        print('ADMIN_AUTH: Admin profile created successfully');
      }

      return response;
    } catch (e) {
      print('ADMIN_AUTH: Sign up error: $e');
      throw Exception('Admin registration failed: $e');
    }
  }

  /// Verify if a user is an active admin
  Future<bool> _verifyAdminStatus(String? userId) async {
    if (userId == null) return false;
    
    try {
      print('ADMIN_AUTH: Verifying admin status for user $userId');
      
      final response = await _supabase
          .from('mfd_admin_users')
          .select('id, is_active, admin_role, permissions')
          .eq('user_id', userId)
          .eq('is_active', true)
          .single();
      
      final isAdmin = response != null;
      print('ADMIN_AUTH: Admin status verified: $isAdmin');
      return isAdmin;
    } catch (e) {
      print('ADMIN_AUTH: Error verifying admin status: $e');
      return false;
    }
  }

  /// Create admin profile in admin_users table
  Future<void> _createAdminProfile({
    required String userId,
    required String adminName,
    required String adminEmail,
    required String adminCompany,
    String? adminPhone,
    String adminRole = 'admin',
  }) async {
    try {
      // Set default permissions based on role
      Map<String, dynamic> permissions = {};
      
      switch (adminRole) {
        case 'super_mfd_admin':
          permissions = {
            'can_create_mfds': true,
            'can_edit_mfds': true,
            'can_delete_mfds': true,
            'can_view_all_data': true,
            'can_manage_admins': true,
            'can_assign_mfds': true,
          };
          break;
        case 'mfd_admin':
          permissions = {
            'can_create_mfds': true,
            'can_edit_mfds': true,
            'can_delete_mfds': false,
            'can_view_all_data': true,
            'can_manage_admins': false,
            'can_assign_mfds': true,
          };
          break;
        case 'mfd_manager':
          permissions = {
            'can_create_mfds': true,
            'can_edit_mfds': true,
            'can_delete_mfds': false,
            'can_view_all_data': false,
            'can_manage_admins': false,
            'can_assign_mfds': false,
          };
          break;
      }
      
      await _supabase.from('mfd_admin_users').insert({
        'user_id': userId,
        'admin_name': adminName,
        'admin_email': adminEmail,
        'admin_company': adminCompany,
        'admin_phone': adminPhone,
        'admin_role': adminRole,
        'permissions': permissions,
        'is_active': true,
      });
      
      print('ADMIN_AUTH: Admin profile created for $adminName');
    } catch (e) {
      print('ADMIN_AUTH: Error creating admin profile: $e');
      throw Exception('Failed to create admin profile: $e');
    }
  }

  /// Get current admin information
  Future<Map<String, dynamic>?> getCurrentAdmin() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      print('ADMIN_AUTH: Fetching current admin info for ${user.id}');
      
      final response = await _supabase
          .from('mfd_admin_users')
          .select('*')
          .eq('user_id', user.id)
          .eq('is_active', true)
          .single();
      
      print('ADMIN_AUTH: Current admin info retrieved');
      return response;
    } catch (e) {
      print('ADMIN_AUTH: Error fetching current admin: $e');
      return null;
    }
  }

  /// Check if current user is an admin
  Future<bool> isCurrentUserAdmin() async {
    return await _verifyAdminStatus(_supabase.auth.currentUser?.id);
  }

  /// Get admin permissions
  Future<Map<String, dynamic>?> getAdminPermissions() async {
    final admin = await getCurrentAdmin();
    return admin?['permissions'] as Map<String, dynamic>?;
  }

  /// Check if admin has specific permission
  Future<bool> hasPermission(String permission) async {
    final permissions = await getAdminPermissions();
    return permissions?[permission] == true;
  }

  /// Update admin profile
  Future<void> updateAdminProfile({
    String? adminName,
    String? adminPhone,
    String? adminCompany,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final updates = <String, dynamic>{};
      if (adminName != null) updates['admin_name'] = adminName;
      if (adminPhone != null) updates['admin_phone'] = adminPhone;
      if (adminCompany != null) updates['admin_company'] = adminCompany;

      if (updates.isNotEmpty) {
        await _supabase
            .from('mfd_admin_users')
            .update(updates)
            .eq('user_id', user.id);
        
        print('ADMIN_AUTH: Admin profile updated successfully');
      }
    } catch (e) {
      print('ADMIN_AUTH: Error updating admin profile: $e');
      throw Exception('Failed to update admin profile: $e');
    }
  }

  /// Deactivate admin account
  Future<void> deactivateAdmin(String adminId) async {
    try {
      // Check if current user has permission to manage admins
      final canManageAdmins = await hasPermission('can_manage_admins');
      if (!canManageAdmins) {
        throw Exception('Insufficient permissions to manage admins');
      }

      await _supabase
          .from('mfd_admin_users')
          .update({'is_active': false})
          .eq('id', adminId);
      
      print('ADMIN_AUTH: Admin $adminId deactivated');
    } catch (e) {
      print('ADMIN_AUTH: Error deactivating admin: $e');
      throw Exception('Failed to deactivate admin: $e');
    }
  }

  /// Get all admins (super admin only)
  Future<List<Map<String, dynamic>>> getAllAdmins() async {
    try {
      final canManageAdmins = await hasPermission('can_manage_admins');
      if (!canManageAdmins) {
        throw Exception('Insufficient permissions to view all admins');
      }

      final response = await _supabase
          .from('mfd_admin_users')
          .select('*')
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('ADMIN_AUTH: Error fetching all admins: $e');
      throw Exception('Failed to fetch admins: $e');
    }
  }

  /// Sign out admin
  Future<void> adminSignOut() async {
    try {
      print('ADMIN_AUTH: Admin signing out');
      
      // Store admin logout flag before signing out
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_admin_logout', true);
      
      await _supabase.auth.signOut();
      print('ADMIN_AUTH: Admin sign out successful');
    } catch (e) {
      print('ADMIN_AUTH: Error during sign out: $e');
      throw Exception('Sign out failed: $e');
    }
  }
}

// Providers for dependency injection
final adminAuthServiceProvider = Provider<AdminAuthService>((ref) {
  return AdminAuthService();
});

final currentAdminProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final adminService = ref.watch(adminAuthServiceProvider);
  return await adminService.getCurrentAdmin();
});

final isAdminProvider = FutureProvider<bool>((ref) async {
  final adminService = ref.watch(adminAuthServiceProvider);
  return await adminService.isCurrentUserAdmin();
});

final adminPermissionsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final adminService = ref.watch(adminAuthServiceProvider);
  return await adminService.getAdminPermissions();
});
