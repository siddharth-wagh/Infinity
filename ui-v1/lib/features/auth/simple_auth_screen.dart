import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../services/auth_service.dart';
import '../../services/mfd_email_autofill_service.dart';

class SimpleAuthScreen extends ConsumerStatefulWidget {
  const SimpleAuthScreen({super.key});

  @override
  ConsumerState<SimpleAuthScreen> createState() => _SimpleAuthScreenState();
}

class _SimpleAuthScreenState extends ConsumerState<SimpleAuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  final _formKey = GlobalKey<FormState>();
  
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  
  List<String> _emailSuggestions = [];
  bool _showSuggestions = false;
  bool _isSettingEmailProgrammatically = false; // Flag to prevent onChanged interference

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
    _loadEmailSuggestions();
    
    // Add listener to password controller to clear email-like text immediately
    _passwordController.addListener(_onPasswordChanged);
    
    // Show suggestions when email field gains focus (if empty)
    _emailFocusNode.addListener(() {
      if (_emailFocusNode.hasFocus && _emailController.text.isEmpty) {
        _loadEmailSuggestions();
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && _emailController.text.isEmpty) {
            setState(() {
              _showSuggestions = _emailSuggestions.isNotEmpty;
            });
          }
        });
      } else {
        setState(() {
          _showSuggestions = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _passwordController.removeListener(_onPasswordChanged);
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    // Only clear if password field clearly contains an email (not just @ and .)
    final text = _passwordController.text;
    // More strict check - must look like a complete email address
    if (RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(text.trim())) {
      // This is definitely an email, clear it
      _passwordController.value = TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }
  }

  void _onEmailChanged() {
    // Only search when field becomes empty (to show suggestions)
    final currentText = _emailController.text;
    if (currentText.isEmpty) {
      _searchEmailSuggestions(currentText);
    } else {
      // Hide suggestions when user types
      setState(() {
        _showSuggestions = false;
      });
    }
  }

  Future<void> _loadEmailSuggestions() async {
    final emails = await MfdEmailAutofillService.getLoggedInEmails();
    if (mounted) {
      setState(() {
        _emailSuggestions = emails;
      });
    }
  }

  Future<void> _searchEmailSuggestions(String query) async {
    if (!_isLogin) {
      setState(() {
        _showSuggestions = false;
      });
      return;
    }

    // Only show suggestions when field is empty
    if (query.isNotEmpty) {
      setState(() {
        _showSuggestions = false;
      });
      return;
    }

    final suggestions = await MfdEmailAutofillService.searchEmails(query);
    if (mounted) {
      setState(() {
        _emailSuggestions = suggestions;
        // Only show suggestions if field is empty and we have suggestions
        _showSuggestions = query.isEmpty && suggestions.isNotEmpty;
      });
    }
  }

  void _selectEmailSuggestion(String email) {
    print('📧 Email suggestion selected: $email');
    
    // Prevent multiple calls
    if (_isSettingEmailProgrammatically) {
      print('📧 Already setting email, ignoring duplicate call');
      return;
    }
    
    // Set flag to prevent onChanged interference
    _isSettingEmailProgrammatically = true;
    
    // Hide suggestions immediately before setting value
    setState(() {
      _showSuggestions = false;
    });
    
    // Use a microtask to ensure setState completes first
    Future.microtask(() {
      if (!mounted) return;
      
      // Set the email value directly
      _emailController.text = email;
      
      print('📧 Email controller value set to: ${_emailController.text}');
      
      // Clear flag and move focus after a short delay
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _isSettingEmailProgrammatically = false;
          print('📧 Flag cleared, final value: ${_emailController.text}');
          
          // Move focus to password field after selection
          _emailFocusNode.unfocus();
          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted) {
              FocusScope.of(context).nextFocus();
            }
          });
        }
      });
    });
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      
      if (_isLogin) {
        // Login
        final response = await authService.signInWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        
        if (response.user != null) {
          // Save email for autofill
          await MfdEmailAutofillService.saveLoggedInEmail(
            _emailController.text.trim().toLowerCase(),
          );
          
          // Trigger autofill save for platform credential managers
          TextInput.finishAutofillContext(shouldSave: true);
          
          _showSnackBar('Login successful!', isError: false);
          await Future.delayed(const Duration(milliseconds: 500));
          print('🔐 LOGIN SUCCESS: User authenticated');
          print('🔐 LOGIN SUCCESS: User ID: ${response.user!.id}');
          
          // Use a post-frame callback to ensure widget is mounted
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              print('🔐 LOGIN SUCCESS: Widget is mounted, redirecting to welcome screen');
              context.go('/welcome');
            }
          });
        } else {
          setState(() {
            _errorMessage = 'Login failed. Please try again.';
            _isLoading = false;
          });
          _showSnackBar('Login failed. Please try again.');
        }
      } else {
        // Signup
        String email = _emailController.text.trim().toLowerCase();
        if (!email.contains('@')) {
          email = '$email@gmail.com';
        }
        
        print('🔐 SIGNUP: Starting registration for $email');
        
        final response = await authService.registerWithEmailAndPassword(
          email: email,
          password: _passwordController.text.trim(),
          displayName: _nameController.text.trim(),
        );
        
        print('🔐 SIGNUP: Registration response received, user: ${response.user?.id}');
        
        if (response.user != null) {
          print('🔐 SIGNUP: Creating MFD profile...');
          
          // Create MFD profile (display name will be set during MFD profile setup)
          try {
            await authService.createMfdProfile(
              name: _nameController.text.trim(),
              phone: null,
              address: null,
            );
            print('🔐 SIGNUP: MFD profile created successfully');
          } catch (profileError) {
            print('🔐 SIGNUP: MFD profile creation failed: $profileError');
            // Continue even if profile creation fails - user can set it up later
            // This might happen if the user already has a profile or if there's a constraint issue
          }
          
          _showSnackBar('Registration successful! You can now sign in.', isError: false);
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) {
            setState(() {
              _isLogin = true;
              _nameController.clear();
              _confirmPasswordController.clear();
              _isLoading = false;
            });
          }
        } else {
          print('🔐 SIGNUP: Registration failed - no user returned');
          setState(() {
            _errorMessage = 'Registration failed. Please try again.';
            _isLoading = false;
          });
          _showSnackBar('Registration failed. Please try again.');
        }
      }
    } catch (e) {
      print('🔐 AUTH ERROR: $e');
      String errorMessage = 'An error occurred. Please try again.';
      
      final errorStr = e.toString().toLowerCase();
      
      if (errorStr.contains('invalid_credentials') || errorStr.contains('invalid login credentials')) {
        errorMessage = 'Invalid email or password.';
      } else if (errorStr.contains('email_already_in_use') || errorStr.contains('email-already-in-use') || errorStr.contains('user already registered')) {
        errorMessage = 'An account already exists with this email address.';
      } else if (errorStr.contains('weak_password') || errorStr.contains('weak-password')) {
        errorMessage = 'Password must be at least 6 characters.';
      } else if (errorStr.contains('email_not_confirmed') || errorStr.contains('email-not-confirmed')) {
        errorMessage = 'Please confirm your email before logging in.';
      } else if (errorStr.contains('duplicate key') || errorStr.contains('unique constraint')) {
        errorMessage = 'An account already exists with this email address.';
      } else {
        // Show the actual error for debugging
        errorMessage = 'Error: ${e.toString().split(':').last.trim()}';
      }
      
      setState(() {
        _errorMessage = errorMessage;
        _isLoading = false;
      });
      
      _showSnackBar(errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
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
                  child: AutofillGroup(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      // Header
                      Text(
                        _isLogin ? 'Welcome Back' : 'Create Account',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isLogin 
                          ? 'Sign in to your account' 
                          : 'Sign up for a new account',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Name field (signup only)
                      if (!_isLogin) ...[
                        TextFormField(
                          controller: _nameController,
                          autofillHints: const [AutofillHints.name],
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: const Icon(Icons.person_outline),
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
                      
                      // Email field with autocomplete
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _emailController,
                            focusNode: _emailFocusNode,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            enableSuggestions: true,
                            autocorrect: false,
                            onChanged: (value) {
                              // Don't interfere if we're setting the value programmatically
                              if (_isSettingEmailProgrammatically) {
                                return;
                              }
                              // Hide suggestions when user starts typing
                              setState(() {
                                _showSuggestions = false;
                              });
                            },
                            decoration: InputDecoration(
                              labelText: 'Email',
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.white,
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
                            onFieldSubmitted: (_) {
                              setState(() {
                                _showSuggestions = false;
                              });
                              // Move focus to password field
                              FocusScope.of(context).nextFocus();
                            },
                          ),
                          // Email suggestions dropdown - only show when field is empty and focused
                          if (_showSuggestions && _emailSuggestions.isNotEmpty && _emailController.text.isEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[300]!),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              constraints: const BoxConstraints(maxHeight: 150),
                              child: ListView.builder(
                                shrinkWrap: true,
                                physics: const ClampingScrollPhysics(),
                                itemCount: _emailSuggestions.length,
                                itemBuilder: (context, index) {
                                  final email = _emailSuggestions[index];
                                  return ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 4,
                                    ),
                                    leading: const Icon(
                                      Icons.history,
                                      size: 18,
                                      color: Colors.grey,
                                    ),
                                    title: Text(
                                      email,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    onTap: () {
                                      _selectEmailSuggestion(email);
                                    },
                                    mouseCursor: SystemMouseCursors.click,
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Password field - properly configured for autofill
                      TextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        obscureText: _obscurePassword,
                        autofillHints: _isLogin 
                            ? const [AutofillHints.password]
                            : const [AutofillHints.newPassword],
                        textInputAction: _isLogin ? TextInputAction.done : TextInputAction.next,
                        keyboardType: TextInputType.visiblePassword,
                        enableSuggestions: false,
                        autocorrect: false,
                        enableInteractiveSelection: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          // Prevent email addresses from being used as password
                          if (RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                            return 'Password cannot be an email address';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          setState(() {
                            _showSuggestions = false;
                          });
                          _handleSubmit();
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Confirm password field (signup only)
                      if (!_isLogin) ...[
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.visiblePassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: const Icon(Icons.lock_outline),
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
                          onFieldSubmitted: (_) => _handleSubmit(),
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
                          onPressed: _isLoading ? null : _handleSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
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
                                _isLogin ? 'Sign In' : 'Create Account',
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
                              ? "Don't have an account? " 
                              : "Already have an account? ",
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          TextButton(
                            onPressed: _isLoading ? null : () {
                              setState(() {
                                _isLogin = !_isLogin;
                                _errorMessage = null;
                                _nameController.clear();
                                _confirmPasswordController.clear();
                              });
                            },
                            child: Text(
                              _isLogin ? 'Sign Up' : 'Sign In',
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Admin Login Option
                      if (_isLogin) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.admin_panel_settings,
                              size: 20,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Are you an MFD Admin? ',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            TextButton(
                              onPressed: _isLoading ? null : () {
                                context.go('/mfd-admin-login');
                              },
                              child: Text(
                                'Login as Admin',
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
    ),
    );
  }
}

