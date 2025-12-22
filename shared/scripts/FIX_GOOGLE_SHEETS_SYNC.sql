-- ============================================================
-- FIX GOOGLE SHEETS 2-WAY SYNC FOR ALL MFDs
-- Run this ENTIRE script in Supabase SQL Editor
-- ============================================================

-- Step 1: Show all MFDs and their sheet registrations
SELECT 
  m.id as mfd_id,
  m.email as mfd_email,
  m.user_id,
  m.google_sheets_enabled,
  sr.sheet_id,
  sr.secret_token,
  sr.is_active,
  sr.last_synced_at
FROM mfds m
LEFT JOIN sheets_registry sr ON m.id = sr.mfd_id
ORDER BY m.email;

-- Step 2: Enable Google Sheets for ALL MFDs
UPDATE mfds 
SET google_sheets_enabled = true
WHERE google_sheets_enabled = false OR google_sheets_enabled IS NULL;

-- Step 3: Ensure all sheet registrations are active
UPDATE sheets_registry
SET is_active = true
WHERE is_active = false OR is_active IS NULL;

-- Step 4: Fix Leonardo's secret token (if needed)
-- Replace 'leonardo' with actual email pattern
UPDATE sheets_registry
SET 
  secret_token = '10087153-c9a9-4c14-9883-7b22421c8173-8cc55e8d-1585-45d6-9f5d-24bb704f5be4',
  updated_at = NOW()
WHERE 
  mfd_id IN (SELECT id FROM mfds WHERE LOWER(email) LIKE '%leonardo%')
  AND is_active = true;

-- Step 5: Verify all MFDs have user_id set correctly
-- This shows any MFDs missing user_id
SELECT id, email, user_id 
FROM mfds 
WHERE user_id IS NULL;

-- Step 6: Show final state of all sheet registrations
SELECT 
  m.email as mfd_email,
  m.user_id,
  sr.sheet_id,
  LEFT(sr.secret_token, 20) || '...' as secret_token_preview,
  sr.is_active,
  sr.last_synced_at
FROM mfds m
JOIN sheets_registry sr ON m.id = sr.mfd_id
WHERE sr.is_active = true
ORDER BY m.email;

-- ============================================================
-- COPY THE secret_token FROM THE RESULTS ABOVE
-- AND PASTE IT INTO YOUR GOOGLE APPS SCRIPT
-- ============================================================













