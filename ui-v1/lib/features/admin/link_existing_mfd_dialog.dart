import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_data_service.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';

/// Dialog for linking existing MFDs to the current admin
class LinkExistingMfdDialog extends ConsumerStatefulWidget {
  const LinkExistingMfdDialog({super.key});

  @override
  ConsumerState<LinkExistingMfdDialog> createState() => _LinkExistingMfdDialogState();
}

class _LinkExistingMfdDialogState extends ConsumerState<LinkExistingMfdDialog> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic>? _foundMfd;
  bool _isLoading = false;
  bool _isLinking = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _searchMfdByEmail() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _foundMfd = null;
    });
    
    try {
      final supabase = Supabase.instance.client;
      final email = _emailController.text.trim();
      
      print('🔍 DEBUG: Searching for MFD with email: $email');
      
      // First, let's check if the MFD exists at all (exact match)
      final mfdExists = await supabase
          .from('mfds')
          .select('id, name, email, phone, address, is_active, created_at, assigned_mfd_admin_id')
          .eq('email', email)
          .maybeSingle();
      
      print('🔍 DEBUG: Exact email match result: $mfdExists');
      
      // If exact match fails, try without RLS restrictions
      if (mfdExists == null) {
        print('🔍 DEBUG: Trying query without RLS restrictions...');
        try {
          final mfdExistsNoRLS = await supabase
              .from('mfds')
              .select('id, name, email, phone, address, is_active, created_at, assigned_mfd_admin_id')
              .eq('email', email)
              .maybeSingle();
          
          print('🔍 DEBUG: Query without RLS result: $mfdExistsNoRLS');
        } catch (e) {
          print('🔍 DEBUG: Error with no-RLS query: $e');
        }
      }
      
      // If exact match fails, try case-insensitive search
      if (mfdExists == null) {
        print('🔍 DEBUG: Trying case-insensitive search...');
        final mfdExistsCaseInsensitive = await supabase
            .from('mfds')
            .select('id, name, email, phone, address, is_active, created_at, assigned_mfd_admin_id')
            .ilike('email', email)
            .maybeSingle();
        
        print('🔍 DEBUG: Case-insensitive match result: $mfdExistsCaseInsensitive');
        
        if (mfdExistsCaseInsensitive != null) {
          print('🔍 DEBUG: Found MFD with case-insensitive search, but email case differs');
          setState(() {
            _isLoading = false;
            _errorMessage = 'Email case mismatch. Please check the exact email address.';
          });
          return;
        }
      }
      
      // If still not found, try partial match to see if MFD exists with similar email
      if (mfdExists == null) {
        print('🔍 DEBUG: Trying partial email search...');
        final partialMatches = await supabase
            .from('mfds')
            .select('id, name, email, is_active')
            .ilike('email', '%${email.split('@')[0]}%')
            .limit(5);
        
        print('🔍 DEBUG: Partial matches found: $partialMatches');
        
        if (partialMatches.isNotEmpty) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'No exact match found. Similar emails exist. Please verify the exact email address.';
          });
          return;
        }
        
        // Check if MFD exists in auth.users table
        print('🔍 DEBUG: Checking auth.users table...');
        try {
          final userExists = await supabase
              .from('auth.users')
              .select('id, email, created_at')
              .eq('email', email)
              .maybeSingle();
          
          print('🔍 DEBUG: User exists in auth.users: $userExists');
          
          if (userExists != null) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'User exists in auth.users but not in mfds table. Please contact support.';
            });
            return;
          }
        } catch (e) {
          print('🔍 DEBUG: Error checking auth.users: $e');
        }
      }
      
      if (mfdExists == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'No MFD found with this email address';
        });
        return;
      }
      
      // Check if MFD is active
      if (mfdExists['is_active'] != true) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'MFD account is inactive';
        });
        return;
      }
      
      // Check if MFD is already assigned
      if (mfdExists['assigned_mfd_admin_id'] != null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'This MFD is already assigned to another admin';
        });
        return;
      }
      
      // If we get here, the MFD is available for linking
      setState(() {
        _isLoading = false;
        _foundMfd = mfdExists;
      });
      
    } catch (e) {
      print('🔍 DEBUG: Error searching for MFD: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error searching for MFD: $e';
      });
    }
  }

  Future<void> _linkMfd() async {
    if (_foundMfd == null) return;
    
    setState(() => _isLinking = true);
    
    try {
      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;
      
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      
      // Get current admin ID
      final adminResponse = await supabase
          .from('mfd_admin_users')
          .select('id')
          .eq('user_id', currentUser.id)
          .eq('is_active', true)
          .single();
      
      final adminId = adminResponse['id'];
      
      // Update MFD to assign to current admin
      await supabase
          .from('mfds')
          .update({
            'assigned_mfd_admin_id': adminId,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', _foundMfd!['id']);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Successfully linked ${_foundMfd!['name']} to your account'),
            backgroundColor: const Color(0xFF00C896),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 3),
          ),
        );
        
        // Refresh the managed MFDs list
        ref.invalidate(managedMfdsProvider);
        ref.invalidate(adminStatisticsProvider);
      }
    } catch (e) {
      setState(() => _isLinking = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error linking MFD: $e'),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.95),
              Colors.white.withOpacity(0.85),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 60,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9B7BFF), Color(0xFF8BD5FF)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.security_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Link Existing MFD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enter exact email address for security',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                  ),
                ],
              ),
            ),
            
            // Email Input Form
            Padding(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MFD Email Address',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Enter exact MFD email address',
                        prefixIcon: const Icon(Icons.email_rounded, color: Color(0xFF9B7BFF)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFF9B7BFF), width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an email address';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    
                    // Search Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _searchMfdByEmail,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9B7BFF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 8,
                          shadowColor: const Color(0xFF9B7BFF).withOpacity(0.3),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.search_rounded, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Search MFD',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Results Section
            if (_foundMfd != null || _errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: _buildResultsSection(),
              ),
            
            // Footer
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Security: Exact email match only',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_errorMessage != null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.error_rounded, color: Colors.red[600], size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _errorMessage!,
                style: TextStyle(
                  color: Colors.red[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_foundMfd != null) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.95),
              Colors.white.withOpacity(0.85),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            // MFD Info
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C896), Color(0xFF00A67E)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C896).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _foundMfd!['name']?.toString().substring(0, 1).toUpperCase() ?? 'M',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _foundMfd!['name'] ?? 'Unknown MFD',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _foundMfd!['email'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Link Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLinking ? null : _linkMfd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C896),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  shadowColor: const Color(0xFF00C896).withOpacity(0.3),
                ),
                child: _isLinking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.link_rounded, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Link MFD to Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
