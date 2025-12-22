# Migration Checklist

## Files to Move to `ui-v1/` (Flutter App)

### Core Flutter Files
- [ ] `lib/` → `ui-v1/lib/`
- [ ] `android/` → `ui-v1/android/`
- [ ] `ios/` → `ui-v1/ios/`
- [ ] `web/` → `ui-v1/web/`
- [ ] `windows/` → `ui-v1/windows/`
- [ ] `macos/` → `ui-v1/macos/`
- [ ] `linux/` → `ui-v1/linux/`
- [ ] `test/` → `ui-v1/test/`
- [ ] `assets/` → `ui-v1/assets/`
- [ ] `pubspec.yaml` → `ui-v1/pubspec.yaml`
- [ ] `pubspec.lock` → `ui-v1/pubspec.lock`
- [ ] `analysis_options.yaml` → `ui-v1/analysis_options.yaml`
- [ ] `l10n.yaml` → `ui-v1/l10n.yaml`
- [ ] `*.iml` files → `ui-v1/`

## Files to Move to `shared/` (Shared Resources)

- [ ] `backend/` → `shared/backend/`
- [ ] `supabase/` → `shared/supabase/`
- [ ] `templates/` → `shared/templates/`
- [ ] `config.env` → `shared/config.env.example` (rename)
- [ ] `env.example` → `shared/config.env.example` (if different)
- [ ] `FIX_GOOGLE_SHEETS_SYNC.sql` → `shared/scripts/FIX_GOOGLE_SHEETS_SYNC.sql`
- [ ] `GOOGLE_APPS_SCRIPT_PASTE_THIS.js` → `shared/scripts/GOOGLE_APPS_SCRIPT_PASTE_THIS.js`
- [ ] `.dockerignore` → `shared/.dockerignore`

## Files to Keep at Root

- [ ] `.gitignore`
- [ ] `README.md` (will update)
- [ ] `LICENSE.txt`
- [ ] `REORGANIZATION_PLAN.md`
- [ ] `MIGRATION_CHECKLIST.md`

## Files to Handle Separately

- [ ] `build/` - Build artifacts (should be in .gitignore)
- [ ] `dist/` - Distribution files (should be in .gitignore)

## After Migration - Path Updates Needed

- [ ] Update `shared/backend/` paths in docker-compose.yml
- [ ] Update `shared/backend/` paths in Dockerfiles
- [ ] Update template paths in backend code
- [ ] Update config.env paths in Flutter app
- [ ] Update any hardcoded paths in scripts

## UI v2 Integration (Next Steps)

- [ ] Get UI v2 location from user
- [ ] Copy UI v2 files to `ui-v2/`
- [ ] Update UI v2 paths to point to `shared/backend`
- [ ] Test both UIs can run independently

