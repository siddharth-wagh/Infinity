# Shared Resources

This folder contains resources shared between UI v1 and UI v2.

## Contents

- **backend/** - FastAPI backend API (used by both UIs)
- **supabase/** - Database migrations and Edge Functions (shared)
- **templates/** - Email and WhatsApp message templates (shared)
- **config.env.example** - Environment configuration template

## Usage

Both UI v1 and UI v2 connect to the same backend API and use the same database.

## Backend API

The FastAPI backend is located in `backend/` and provides:
- REST API endpoints
- AI/ML services (OpenAI, Whisper)
- Communication services (WhatsApp, Email)
- Scheduled jobs and workers

## Database

Supabase configuration and migrations are in `supabase/`:
- Database migrations
- Edge Functions (TypeScript)
- Row Level Security (RLS) policies

