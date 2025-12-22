// App configuration flags for development modes

class AppConfig {
  // When true, the app uses in-memory/mock data sources and bypasses backend
  static const bool useMockData = false;

  // When true, router will not enforce auth redirects
  static const bool bypassAuth = false;

  // When true, disables session persistence to prevent auto-login in packaged apps
  // This ensures users must log in fresh each time the app starts
  static const bool disableSessionPersistence = true;

  // Supabase (PostgreSQL) credentials - fill these from your Supabase project
  // Example URL: https://YOUR-PROJECT-REF.supabase.co
  // Example anon key: long JWT string from Project Settings → API
  static const String supabaseUrl = 'https://unhnjihgcqpqamydhpjj.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVuaG5qaWhnY3FwcWFteWRocGpqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU5NzU5NzEsImV4cCI6MjA3MTU1MTk3MX0.FF9V9af5ZpS-2eitrbepDPNEB4R0DEj6FYv6_1_Pgd0';
}

class GmailConfig {
  static const String gmailAddress = 'info.systematicinvestments@gmail.com';
  static const String appPassword = 'drkzoaidalfqrdxk';
  static const String clientId = '957136735649-n7a4u2u5p00e9edivo39ua82k97j196t.apps.googleusercontent.com';
  static const String clientSecret = 'GOCSPX-1RlUe8Ipq0JPjIy9e1j0uNmQ3_Z';
}

class MfdAdminConfig {
  // Enable/disable MFD admin system
  static const bool enableMfdAdminSystem = true;
  
  // Optional signup code for MFD admin registration (leave empty to disable)
  static const String mfdAdminSignupCode = 'MFD_ADMIN2024';
  
  // Default MFD admin role for new registrations
  static const String defaultMfdAdminRole = 'mfd_admin';
  
  // MFD admin system settings
  static const bool requireEmailVerification = true;
  static const bool allowMfdAdminSelfRegistration = true;
  
  // Permission settings
  static const Map<String, bool> defaultMfdAdminPermissions = {
    'can_create_mfds': true,
    'can_edit_mfds': true,
    'can_delete_mfds': false,
    'can_view_all_data': true,
    'can_manage_admins': false,
    'can_assign_mfds': true,
  };
  
  static const Map<String, bool> superMfdAdminPermissions = {
    'can_create_mfds': true,
    'can_edit_mfds': true,
    'can_delete_mfds': true,
    'can_view_all_data': true,
    'can_manage_admins': true,
    'can_assign_mfds': true,
  };
}

class ShardulConfig {
  // OpenAI API Key for Shardul AI (get from config.env or environment variable)
  // This should be set in config.env as OPENAI_API_KEY
  static const String openaiApiKey = ''; // Leave empty, will be loaded from config.env
  
  // Shardul Backend URL
  // Use 10.0.2.2 for Android emulator, localhost for other platforms
  static const String shardulBaseUrl = 'http://10.0.2.2:8000';
  
  // Shardul Backend Port
  static const int shardulPort = 8000;
}



