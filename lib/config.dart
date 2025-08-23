// App configuration flags for development modes

class AppConfig {
  // When true, the app uses in-memory/mock data sources and bypasses backend
  static const bool useMockData = true;

  // When true, router will not enforce auth redirects
  static const bool bypassAuth = true;

  // Supabase (PostgreSQL) credentials - fill these from your Supabase project
  // Example URL: https://YOUR-PROJECT-REF.supabase.co
  // Example anon key: long JWT string from Project Settings → API
  static const String supabaseUrl = '';
  static const String supabaseAnonKey = '';
}




