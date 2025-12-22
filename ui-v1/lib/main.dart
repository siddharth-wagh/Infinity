import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'l10n/app_localizations.dart';
import 'theme.dart';
import 'router.dart';
import 'services/firebase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'data/providers/language_provider.dart';
import 'services/language_service.dart';
import 'services/notification_service.dart';
import 'services/daily_task_service.dart';
import 'services/daily_reminder_service.dart';
import 'services/daily_email_scheduler.dart';
import 'services/google_sheets_auto_sync_service.dart';
import 'services/midnight_carryforward_service.dart';
import 'features/shardul/widgets/shardul_floating_button.dart';
import 'data/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables from config.env file
  try {
    await dotenv.load(fileName: "config.env");
    print('✅ Environment variables loaded from config.env file');
  } catch (e) {
    print('⚠️ Could not load config.env file: $e');
  }
  
  // Initialize Firebase (skip in mock mode)
  if (!AppConfig.useMockData) {
    await FirebaseService.initialize();
  }

  // Initialize Supabase when credentials are provided
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
      // Configure auth options based on session persistence setting
      authOptions: FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        // Disable auto-refresh if session persistence is disabled
        autoRefreshToken: !AppConfig.disableSessionPersistence,
      ),
    );
    
    // Clear any existing session on app startup if session persistence is disabled
    // This ensures users must log in fresh each time the packaged app starts
    if (AppConfig.disableSessionPersistence) {
      try {
        final supabase = Supabase.instance.client;
        await supabase.auth.signOut();
        print('✅ Cleared existing session on app startup (session persistence disabled)');
      } catch (e) {
        print('⚠️ Could not clear session on startup: $e');
      }
    }
  }
  
  // Initialize services
  // DISABLED: Annoying 9 PM reminder dialogs
  // await NotificationService().initialize();
  DailyTaskService().initialize();
  
  // Initialize midnight carry-forward service for Tasks, Touchpoints, EBUs, and Prospects/Leads
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    MidnightCarryForwardService().initialize();
  }
  
  // Stop any existing reminder timers
  NotificationService().stopAllReminders();
  DailyReminderService().stopAllReminders();
  
  // Initialize daily email scheduler
  await DailyEmailScheduler.initialize();
  
  // Initialize Google Sheets auto-sync service (if Supabase is configured)
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      await GoogleSheetsAutoSyncService().initialize();
      print('✅ Google Sheets auto-sync service initialized');
    } catch (e) {
      print('⚠️ Could not initialize Google Sheets auto-sync: $e');
    }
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

class Advisor360App extends ConsumerStatefulWidget {
  const Advisor360App({super.key});

  @override
  ConsumerState<Advisor360App> createState() => _Advisor360AppState();
}

class _Advisor360AppState extends ConsumerState<Advisor360App> with WidgetsBindingObserver {
  bool _callbackSet = false;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Set up callback only once after dependencies are available (ref is ready)
    if (!_callbackSet) {
      _callbackSet = true;
      GoogleSheetsAutoSyncService().setPullSyncCallback(() {
        // Invalidate clients and Prospects/Leads providers to refresh UI after pull sync
        if (mounted) {
          ref.invalidate(clientsProvider);
          ref.invalidate(ncaEntriesProvider);
          // Also refresh all related providers
          print('🔄 Auto-refreshed clients and Prospects/Leads lists after pull sync from Google Sheets');
        }
      });
      print('✅ Pull sync callback registered');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // App came to foreground - trigger auto-sync
      GoogleSheetsAutoSyncService().onAppForeground();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // App went to background - reduce polling frequency
      GoogleSheetsAutoSyncService().onAppBackground();
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final currentLocale = ref.watch(currentLanguageProvider);
    
    return MaterialApp.router(
      title: 'Advisor-360',
      debugShowCheckedModeBanner: false,
      
      // Localization configuration
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LanguageService.supportedLocales,
      locale: currentLocale,
      
      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      // Force light theme on phones (web or native) for a bright, friendly mobile UI
      themeMode: ThemeMode.system,
      
      // Router configuration
      routerConfig: router,
      
      // Performance optimizations + Shardul floating button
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
        final themed = isPhone ? Theme(data: AppTheme.lightTheme, child: scaled) : scaled;
        
        return themed;
      },
    );
  }
}