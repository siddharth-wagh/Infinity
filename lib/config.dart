// App configuration flags for development modes

class AppConfig {
  // When true, the app uses in-memory/mock data sources and bypasses backend
  static const bool useMockData = true;

  // When true, router will not enforce auth redirects
  static const bool bypassAuth = true;

  // Supabase (PostgreSQL) credentials - fill these from your Supabase project
  // Example URL: https://YOUR-PROJECT-REF.supabase.co
  // Example anon key: long JWT string from Project Settings → API
  static const String supabaseUrl = 'https://unhnjihgcqpqamydhpjj.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVuaG5qaWhnY3FwcWFteWRocGpqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU5NzU5NzEsImV4cCI6MjA3MTU1MTk3MX0.FF9V9af5ZpS-2eitrbepDPNEB4R0DEj6FYv6_1_Pgd0';
}




