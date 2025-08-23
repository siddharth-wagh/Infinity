import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'theme.dart';
import 'router.dart';
import 'services/firebase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (skip in mock mode)
  if (!AppConfig.useMockData) {
    await FirebaseService.initialize();
  }

  // Initialize Supabase when credentials are provided
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }
  
  // Set system UI overlay style for performance
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  // Phone optimization: lock to portrait on mobile platforms
  final isMobilePlatform = defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  if (isMobilePlatform) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  } else {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
  
  runApp(const ProviderScope(child: Advisor360App()));
}

class Advisor360App extends ConsumerWidget {
  const Advisor360App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'Advisor-360',
      debugShowCheckedModeBanner: false,
      
      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      // Force light theme on phones (web or native) for a bright, friendly mobile UI
      themeMode: ThemeMode.system,
      
      // Router configuration
      routerConfig: router,
      
      // Performance optimizations
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final isPhone = mq.size.shortestSide < 600; // treat small screens as phone
        final scaled = MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(
              mq.textScaler.scale(1.0).clamp(0.8, 1.3),
            ),
          ),
          child: child!,
        );
        // On phones, overlay the light theme regardless of system mode
        return isPhone ? Theme(data: AppTheme.lightTheme, child: scaled) : scaled;
      },
    );
  }
}