# Supabase (PostgreSQL) setup

## 1) Create project
- Go to https://app.supabase.com → New project
- Set a strong DB password → wait for project ready
- In Settings → API, copy Project URL and anon public key

## 2) Apply schema
- Open SQL Editor → paste contents of `db/schema.sql` → Run

## 3) Enable RLS later (optional now)
- In Table editor: enable RLS per table and add policies per your org

## 4) Configure app
- Open `lib/config.dart` and set:
```dart
static const String supabaseUrl = 'https://YOUR-PROJECT-REF.supabase.co';
static const String supabaseAnonKey = 'YOUR-ANON-KEY';
```
- Ensure `assets/data/*` are included in `pubspec.yaml` (already added)

## 5) Seed data (from bundled JSON)
In any bootstrapping flow (e.g., a debug button), call:
```dart
import 'services/supabase_service.dart';

await SupabaseService.seedClientsFromAssets();
await SupabaseService.seedPortfoliosFromAssets();
```

## 6) Query examples
```dart
final clients = await Supabase.instance.client
  .from('clients')
  .select()
  .order('name');

final tasks = await Supabase.instance.client
  .from('tasks')
  .select()
  .eq('client_id', 'client_001')
  .order('due_date');
```

## Notes
- The schema mirrors the existing app models and supports analytics.
- Harden later with RLS policies per advisor, unique constraints for PAN/Aadhaar as needed.
