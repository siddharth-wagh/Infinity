import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../services/audio_service.dart';
import 'dart:async';

class WelcomeAnimationScreen extends StatefulWidget {
  const WelcomeAnimationScreen({super.key});

  @override
  State<WelcomeAnimationScreen> createState() => _WelcomeAnimationScreenState();
}

class _WelcomeAnimationScreenState extends State<WelcomeAnimationScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _textController;
  late AnimationController _heartbeatController;
  
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _textAnimation;
  late Animation<double> _heartbeatAnimation;
  

  @override
  void initState() {
    super.initState();
    
    print('WelcomeAnimationScreen: initState called');
    
    // Initialize animation controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    
    _textController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );
    
    _heartbeatController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Initialize animations
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _textAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeInOut,
    ));
    
    _heartbeatAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _heartbeatController,
      curve: Curves.easeInOut,
    ));

    // Start heartbeat animation
    _heartbeatController.repeat(reverse: true);
    
    // Start animations sequence
    _startAnimationSequence();
  }

  void _startAnimationSequence() async {
    print('WelcomeAnimationScreen: Starting animation sequence');
    
    // Start fade animation immediately
    _fadeController.forward();
    
    // Start audio and animations together
    await _playWelcomeAudio();
    
    // Start scale animation after audio begins
    await Future.delayed(const Duration(milliseconds: 200));
    _scaleController.forward();
    
    // Start slide animation
    await Future.delayed(const Duration(milliseconds: 300));
    _slideController.forward();
    
    // Start text animation
    await Future.delayed(const Duration(milliseconds: 500));
    _textController.forward();
    
    // Wait for audio to complete (2.85 seconds) + extra time for animations
    await Future.delayed(const Duration(milliseconds: 3000));
    
    // Navigate to dashboard after everything is complete
    if (mounted) {
      print('WelcomeAnimationScreen: Navigating to dashboard');
      context.go('/dashboard');
    }
  }


  Future<void> _playWelcomeAudio() async {
    try {
      print('WelcomeScreen: Starting audio playback');
      // Use the audio service to play welcome greeting
      await AudioService.playWelcomeGreeting();
      print('WelcomeScreen: Audio playback started (not waiting for completion)');
    } catch (e) {
      print('Error playing welcome audio: $e');
      // Fallback to system sound
      await SystemSound.play(SystemSoundType.alert);
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    _textController.dispose();
    _heartbeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('🎬 WELCOME SCREEN: Building welcome screen widget');
    return Scaffold(
      backgroundColor: const Color(0xFF1E3A8A), // Deep blue background
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1E3A8A),
              const Color(0xFF3B82F6),
              const Color(0xFF60A5FA),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Infinity Logo with Animation
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: AnimatedBuilder(
                      animation: _fadeAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _fadeAnimation.value,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.2),
                                  Colors.white.withOpacity(0.1),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: AnimatedBuilder(
                              animation: _heartbeatAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _heartbeatAnimation.value,
                                  child: const Icon(
                                    Icons.all_inclusive,
                                    size: 60,
                                    color: Colors.white,
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 40),
              
              // Welcome Text with Slide Animation
              AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) {
                  return SlideTransition(
                    position: _slideAnimation,
                    child: AnimatedBuilder(
                      animation: _textAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _textAnimation.value,
                          child: Column(
                          children: [
                            const Text(
                              'Hello Boss,',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 2.0,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'The Future is Here!',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFF6C343), // Gold color
                                letterSpacing: 1.5,
                              ),
                            ),
                              const SizedBox(height: 24),
                              Container(
                                width: 200,
                                height: 4,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withOpacity(0.3),
                                      const Color(0xFFF6C343),
                                      Colors.white.withOpacity(0.3),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 60),
              
              // Loading indicator
            ],
          ),
        ),
      ),
    );
  }
}
