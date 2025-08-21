import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class ModernAuthScreen extends StatefulWidget {
  const ModernAuthScreen({super.key});

  @override
  State<ModernAuthScreen> createState() => _ModernAuthScreenState();
}

class _ModernAuthScreenState extends State<ModernAuthScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  final _signupNameCtrl = TextEditingController();
  final _signupEmailCtrl = TextEditingController();
  final _signupPassCtrl = TextEditingController();
  final _signupConfirmCtrl = TextEditingController();

  final _loginKey = GlobalKey<FormState>();
  final _signupKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailCtrl.dispose();
    _loginPassCtrl.dispose();
    _signupNameCtrl.dispose();
    _signupEmailCtrl.dispose();
    _signupPassCtrl.dispose();
    _signupConfirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isSmall = size.width <= 420;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Center(
              child: Text(
                'SELECT BYPASS FOR PROTOTYPE',
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.go('/nca-ebu-selection'),
            child: Text('Bypass →', style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.green.shade50, Colors.green.shade100],
              ),
            ),
          ),
          // Decorative circles
          Positioned(
            left: -60,
            top: -60,
            child: _blob(180, Colors.green.withOpacity(0.10)),
          ),
          Positioned(
            right: -50,
            bottom: -50,
            child: _blob(220, Colors.green.withOpacity(0.10)),
          ),

          // Center card with scroll to avoid overflow on 320/375/425 widths
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: isSmall ? 8 : 24, vertical: isSmall ? 24 : 48),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isSmall ? size.width - 24 : 980,
                ),
                child: _authCard(theme, isSmall),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 50, spreadRadius: 10),
        ],
      ),
    );
  }

  Widget _authCard(ThemeData theme, bool isSmall) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        border: Border.all(color: Colors.green.withOpacity(0.15)),
        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.15), blurRadius: 18, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: EdgeInsets.all(isSmall ? 16 : 28),
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth > 760;
                final left = _introPanel(theme, isSmall);
                final right = _formPanel(theme, isSmall);
                return wide
                    ? Row(children: [
                        Expanded(child: left),
                        const SizedBox(width: 24),
                        Expanded(child: right),
                      ])
                    : Column(children: [left, const SizedBox(height: 16), right]);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _introPanel(ThemeData theme, bool isSmall) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Welcome to', style: theme.textTheme.titleLarge?.copyWith(color: Colors.green.shade700)),
        Text(
          'Advisor 360',
          style: theme.textTheme.displaySmall?.copyWith(
            color: Colors.green.shade800,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Plan, track, and grow your client portfolio with a delightful workflow.',
          style: theme.textTheme.titleMedium?.copyWith(color: Colors.black54),
        ),
        const SizedBox(height: 20),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isSmall ? 220 : 320, maxHeight: isSmall ? 160 : 220),
            child: Lottie.asset('assets/animations/Money Investment.json', repeat: true),
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: const [
            _Chip(text: 'NCA'),
            _Chip(text: 'EBU'),
            _Chip(text: 'Analytics'),
            _Chip(text: 'Tasks'),
          ],
        ),
      ],
    );
  }

  Widget _formPanel(ThemeData theme, bool isSmall) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(color: Colors.green.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
          child: TabBar(
            controller: _tabController,
            tabs: const [Tab(text: 'Login'), Tab(text: 'Sign Up')],
            indicator: BoxDecoration(
              color: Colors.green.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            labelColor: Colors.green.shade800,
            unselectedLabelColor: Colors.green.shade600,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final screenH = MediaQuery.of(context).size.height;
          // Compute a safe content height: take up to 55% of screen on tiny phones
          final double target = screenH * (screenH < 700 ? 0.55 : 0.6);
          final double fallback = isSmall ? 280 : 340;
          final double height = target.clamp(240, fallback);
          return SizedBox(
            height: height,
            child: TabBarView(
              controller: _tabController,
              children: [
                _loginForm(theme),
                _signupForm(theme),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _loginForm(ThemeData theme) {
    return Form(
      key: _loginKey,
      child: Column(
        children: [
          _input(
            icon: Icons.email_outlined,
            hint: 'Email',
            controller: _loginEmailCtrl,
            validator: _emailValidator,
          ),
          const SizedBox(height: 12),
          _input(
            icon: Icons.lock_outline,
            hint: 'Password',
            controller: _loginPassCtrl,
            obscure: true,
            validator: (v) => v != null && v.length >= 6 ? null : 'Min 6 chars',
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_loginKey.currentState!.validate()) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mock login successful')));
                  context.go('/nca-ebu-selection');
                }
              },
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), backgroundColor: Colors.green, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Login'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signupForm(ThemeData theme) {
    return Form(
      key: _signupKey,
      child: SingleChildScrollView(
        child: Column(
          children: [
            _input(icon: Icons.person_outline, hint: 'Full Name', controller: _signupNameCtrl, validator: _required),
            const SizedBox(height: 12),
            _input(icon: Icons.email_outlined, hint: 'Email', controller: _signupEmailCtrl, validator: _emailValidator),
            const SizedBox(height: 12),
            _input(icon: Icons.lock_outline, hint: 'Password', controller: _signupPassCtrl, obscure: true, validator: _passwordValidator),
            const SizedBox(height: 12),
            _input(icon: Icons.lock, hint: 'Confirm Password', controller: _signupConfirmCtrl, obscure: true, validator: (v) {
              if (v == null || v.isEmpty) return 'Required';
              if (v != _signupPassCtrl.text) return 'Passwords do not match';
              return null;
            }),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_signupKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mock account created')));
                    context.go('/nca-ebu-selection');
                  }
                },
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), backgroundColor: Colors.green.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text('Create Account'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input({
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.green.shade700),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black54),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.green.withOpacity(0.3))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.green.withOpacity(0.3))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.green)),
      ),
    );
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
  String? _emailValidator(String? v) {
    if (v == null || v.isEmpty) return 'Required';
    final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v);
    return ok ? null : 'Invalid email';
  }
  String? _passwordValidator(String? v) => (v != null && v.length >= 6) ? null : 'Min 6 chars';
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }
}


