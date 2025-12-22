# Infinity Repository Reorganization Plan

## Current Structure Analysis

### UI v1 Components (Flutter App - to move to `ui-v1/`)
- `lib/` - Flutter application code
- `android/` - Android platform files
- `ios/` - iOS platform files
- `web/` - Web platform files
- `windows/` - Windows platform files
- `macos/` - macOS platform files
- `linux/` - Linux platform files
- `test/` - Flutter tests
- `assets/` - UI-specific assets (images, fonts, animations, etc.)
- `pubspec.yaml` - Flutter dependencies
- `pubspec.lock` - Flutter lock file
- `analysis_options.yaml` - Dart analysis options
- `l10n.yaml` - Localization config
- `*.iml` - IDE files

### Shared Components (to move to `shared/`)
- `backend/` - FastAPI backend (used by both UIs)
- `supabase/` - Database migrations and functions (shared)
- `templates/` - Email/WhatsApp templates (shared)
- `config.env` / `env.example` - Environment configs
- `.dockerignore` - Docker config
- `FIX_GOOGLE_SHEETS_SYNC.sql` - Database scripts
- `GOOGLE_APPS_SCRIPT_PASTE_THIS.js` - Google Apps Script

### Root Level (keep at root)
- `.gitignore` - Git ignore rules
- `README.md` - Main project documentation
- `LICENSE.txt` - License file

## Proposed Structure

```
Infinity/
├── ui-v1/                    # Current UI (Advisor360)
│   ├── lib/
│   ├── android/
│   ├── ios/
│   ├── web/
│   ├── windows/
│   ├── macos/
│   ├── linux/
│   ├── test/
│   ├── assets/
│   ├── pubspec.yaml
│   └── ...
│
├── ui-v2/                    # Next-gen UI (placeholder)
│   └── README.md            # Coming soon
│
├── shared/                   # Shared resources
│   ├── backend/             # FastAPI backend
│   ├── supabase/            # Database & functions
│   ├── templates/            # Email/WhatsApp templates
│   ├── config.env.example    # Environment template
│   └── scripts/              # Utility scripts
│
├── .gitignore
├── README.md                 # Main project README
└── LICENSE.txt
```

## Migration Steps

1. ✅ Create `ui-v1/` folder
2. ✅ Move Flutter app files to `ui-v1/`
3. ✅ Create `shared/` folder
4. ✅ Move shared resources to `shared/`
5. ✅ Create `ui-v2/` placeholder
6. ✅ Update paths in configuration files
7. ✅ Update README with new structure
8. ✅ Test that everything still works

## Notes

- Both UIs will share the same backend API
- Both UIs will use the same Supabase database
- UI v2 will eventually replace UI v1, but not yet
- All paths in backend/configs need to be updated after move

