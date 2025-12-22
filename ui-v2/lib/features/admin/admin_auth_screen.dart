import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';

/// AdminAuthScreen - STRICT SEPARATION FROM MFD LOGIN
/// 
/// This screen handles ONLY admin authentication and should NEVER:
/// - Load mfdProfileProvider or any MFD-related providers
/// - Redirect to /dashboard (MFD dashboard)
/// - Access MFD-specific data or services
/// 
/// Admin users are stored in mfd_admin_users table and have separate
/// authentication flow from regular MFD users.

class AdminAuthScreen extends ConsumerStatefulWidget {
  const AdminAuthScreen({super.key});

  @override
  ConsumerState<AdminAuthScreen> createState() => _AdminAuthScreenState();
}

class _AdminAuthScreenState extends ConsumerState<AdminAuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _phoneController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();
  
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    
    print('ADMIN_AUTH_SCREEN: Showing SnackBar: $message');
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
        elevation: 8,
      ),
    );
  }

  // Safe SnackBar method with additional mounted checks
  void _safeShowSnackBar(String msg, {Color? color}) {
    if (!mounted) {
      print('ADMIN_AUTH_SCREEN: Widget unmounted, skipping SnackBar: $msg');
      return;
    }
    
    print('ADMIN_AUTH_SCREEN: Safe SnackBar displayed: $msg');
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: color ?? Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
        elevation: 8,
      ),
    );
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // CRITICAL: This method handles ONLY admin authentication
    // If user is not in mfd_admin_users table, show error and STAY on this page
    // NO REDIRECTION to MFD login or any other page

    try {
      final supabase = Supabase.instance.client;
      
      if (_isLogin) {
        // Admin Login - Step 1: Authenticate with Supabase
        print('ADMIN_AUTH: Starting admin login...');
        print('ADMIN_AUTH: Email: ${_emailController.text.trim()}');
        
        final authResponse = await supabase.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        
        if (authResponse.user == null) {
          print('ADMIN_AUTH: Authentication failed - no user returned');
          throw Exception('Authentication failed');
        }
        
        print('ADMIN_AUTH: Authentication successful for user ${authResponse.user!.id}');
        print('ADMIN_AUTH: Verifying admin status...');
        
        // Step 2: Check if user exists in admin_users table and is active
        print('ADMIN_AUTH: Checking if user is in mfd_admin_users table...');
        
        final adminResponse = await supabase
            .from('mfd_admin_users')
            .select('id, admin_name, admin_role, is_active')
            .eq('user_id', authResponse.user!.id)
            .eq('is_active', true)
            .maybeSingle();
        
        if (adminResponse == null) {
          // User is not an admin - this is the key case for MFD users
          print('ADMIN_AUTH: User not found in mfd_admin_users table');
          print('ADMIN_AUTH: This user exists in auth but is NOT an admin');
          print('ADMIN_AUTH: Signing out non-admin user immediately');
          
          // Sign out the user immediately
          await supabase.auth.signOut();
          
          // CRITICAL: Check mounted status immediately after signOut
          if (!mounted) {
            print('ADMIN_AUTH: Widget unmounted after signOut, skipping UI updates');
            return;
          }
          
          // Refresh auth state providers to ensure they reflect the sign out
          ref.invalidate(adminAuthStateProvider);
          ref.invalidate(isAdminProvider);
          ref.invalidate(mfdAuthStateProvider);
          ref.invalidate(isMfdProvider);
          
          // Show the specific error message and stay on page
          print('ADMIN_AUTH: Showing error message - NO REDIRECTION');
          _safeShowSnackBar('NO SUCH MFD ADMIN FOUND WRONG CREDENTIALS', color: Colors.red.shade600);
          
          if (mounted) {
            setState(() {
              _errorMessage = 'NO SUCH MFD ADMIN FOUND WRONG CREDENTIALS';
              _isLoading = false;
            });
          }
          return; // Exit early - NO REDIRECTION EVER
        }
        
        // User is an admin - proceed with success
        print('ADMIN_AUTH: User is admin → success');
        print('ADMIN_AUTH: Admin name: ${adminResponse['admin_name']}');
        print('ADMIN_AUTH: Admin role: ${adminResponse['admin_role']}');
        
        if (mounted) {
          // Refresh all auth state providers to ensure they're up to date
          ref.invalidate(adminAuthStateProvider);
          ref.invalidate(isAdminProvider);
          ref.invalidate(mfdAuthStateProvider);
          ref.invalidate(isMfdProvider);
          
          _safeShowSnackBar('Welcome back, ${adminResponse['admin_name']}!', color: Colors.green.shade600);
          
          // Wait for providers to refresh before navigation
          await Future.delayed(const Duration(milliseconds: 500));
          
          // Force refresh the admin provider one more time
          try {
            final refreshedAdmin = await ref.read(adminAuthStateProvider.future);
            print('ADMIN_AUTH: Refreshed admin data: $refreshedAdmin');
          } catch (e) {
            print('ADMIN_AUTH: Error refreshing admin data: $e');
          }
          
          // CRITICAL: Check mounted again before navigation
          if (mounted) {
            // CRITICAL: Navigate ONLY to admin dashboard - NEVER to MFD dashboard
            // This ensures strict separation between admin and MFD authentication
            context.go('/mfd-admin-dashboard');
          }
        }
      } else {
        // Admin Registration
        print('ADMIN_AUTH: Starting admin registration...');
        print('ADMIN_AUTH: Email: ${_emailController.text.trim()}');
        print('ADMIN_AUTH: Name: ${_nameController.text.trim()}');
        
        // Step 1: Register user with Supabase
        final authResponse = await supabase.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        
        if (authResponse.user == null) {
          print('ADMIN_AUTH: Registration failed - no user returned');
          throw Exception('Registration failed');
        }
        
        print('ADMIN_AUTH: User registration successful for ${authResponse.user!.id}');
        print('ADMIN_AUTH: Creating admin record...');
        
        // Step 2: Insert admin record
        await supabase.from('mfd_admin_users').insert({
          'user_id': authResponse.user!.id,
          'admin_name': _nameController.text.trim(),
          'admin_email': _emailController.text.trim(),
          'admin_phone': _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
          'admin_company': _companyController.text.trim(),
          'admin_role': 'mfd_admin',
          'is_active': true,
        });
        
        print('ADMIN_AUTH: Admin record created successfully');
        print('ADMIN_AUTH: Admin registration complete for ${_nameController.text.trim()}');
        
        if (mounted) {
          // Refresh all auth state providers to ensure they're up to date
          ref.invalidate(adminAuthStateProvider);
          ref.invalidate(isAdminProvider);
          ref.invalidate(mfdAuthStateProvider);
          ref.invalidate(isMfdProvider);
          
          _safeShowSnackBar('Admin account created successfully!', color: Colors.green.shade600);
          await Future.delayed(const Duration(seconds: 2));
          
          // CRITICAL: Check mounted again before navigation
          if (mounted) {
            // CRITICAL: Navigate ONLY to admin dashboard - NEVER to MFD dashboard
            // This ensures strict separation between admin and MFD authentication
            context.go('/mfd-admin-dashboard');
          }
        }
      }
    } catch (e) {
      print('ADMIN_AUTH_SCREEN: Caught authentication error: $e');
      if (mounted) {
        String errorMessage = 'Something went wrong. Please try again.';
        
        // Parse specific authentication error messages
        if (e.toString().contains('invalid_credentials') || 
            e.toString().contains('Invalid login credentials')) {
          errorMessage = 'Incorrect email or password';
        } else if (e.toString().contains('Email not confirmed')) {
          errorMessage = 'Please check your email and confirm your account';
        } else if (e.toString().contains('User already registered')) {
          errorMessage = 'An account with this email already exists';
        } else if (e.toString().contains('Invalid email')) {
          errorMessage = 'Please enter a valid email address';
        } else if (e.toString().contains('Password should be at least')) {
          errorMessage = 'Password must be at least 6 characters long';
        }
        
        print('ADMIN_AUTH_SCREEN: Final error message: $errorMessage');
        
        // Always show SnackBar for errors (with mounted check)
        _safeShowSnackBar(errorMessage, color: Colors.red.shade600);
        
        if (mounted) {
          // Set state for inline error display
          setState(() {
            _errorMessage = errorMessage;
            _isLoading = false;
          });
        }
        
        // CRITICAL: NO NAVIGATION ON ERROR - STAY ON ADMIN LOGIN PAGE
        print('ADMIN_AUTH_SCREEN: Authentication error occurred - staying on admin login page, NO REDIRECTION');
      } else {
        // Widget is unmounted, just reset loading state without UI updates
        print('ADMIN_AUTH_SCREEN: Widget unmounted, skipping UI updates');
      }
    }
    
    // Final safety check - ensure loading state is reset even if something goes wrong
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Admin Portal Header with Shield Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.purple.shade100,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.admin_panel_settings,
                              size: 32,
                              color: Colors.purple.shade700,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Admin Portal',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purple.shade800,
                                ),
                              ),
                              Text(
                                _isLogin ? 'Administrator Access' : 'Create Admin Account',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.purple.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // Name field (registration only)
                      if (!_isLogin) ...[
                        TextFormField(
controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: const Icon(Icons.person_outline,

),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Email field
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.purple.shade600, width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Password field
                      TextFormField(
controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline,

),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility : Icons.visibility_off,
                              color: Colors.grey.shade600,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.purple.shade600, width: 2),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) => _handleAuth(),
                      ),
                      const SizedBox(height: 16),
                      
                      // Confirm password field (registration only)
                      if (!_isLogin) ...[
                        TextFormField(
controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: const Icon(Icons.lock_outline,

),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword = !_obscureConfirmPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _handleAuth(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Company field (registration only)
                      if (!_isLogin) ...[
                        TextFormField(
controller: _companyController,
                          decoration: InputDecoration(
                            labelText: 'Company/Organization',
                            prefixIcon: const Icon(Icons.business_outlined,

),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your company';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Phone field (registration only)
                      if (!_isLogin) ...[
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Phone Number (Optional)',
                            prefixIcon: const Icon(Icons.phone_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      
                      // Error message
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                      
                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleAuth,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple.shade600,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: Colors.purple.shade300,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
                                  _isLogin ? 'Admin Sign In' : 'Create Admin Account',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Toggle between login and signup
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isLogin 
                              ? "Don't have an admin account? " 
                              : "Already have an admin account? ",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          TextButton(
                            onPressed: _isLoading ? null : () {
                              setState(() {
                                _isLogin = !_isLogin;
                                _errorMessage = null;
                                _nameController.clear();
                                _companyController.clear();
                                _phoneController.clear();
                                _confirmPasswordController.clear();
                              });
                            },
                            child: Text(
                              _isLogin ? 'Sign Up' : 'Sign In',
                              style: TextStyle(
                                color: Colors.purple.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Back to regular login section
                      if (_isLogin) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_back,
                              size: 20,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Back to regular MFD login? ',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            TextButton(
                              onPressed: _isLoading ? null : () {
                                context.go('/login');
                              },
                              child: Text(
                                'Go to MFD Login',
                                style: TextStyle(
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}