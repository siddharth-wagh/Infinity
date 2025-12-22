-- Revert migration: Remove Child Education Plan grouping fields
-- Run this if you need to revert the changes from 20250120_add_child_education_goal_fields.sql

-- Drop index first (if it exists)
DROP INDEX IF EXISTS idx_goals_timeline_group;

-- Remove columns from goals table
ALTER TABLE goals 
DROP COLUMN IF EXISTS stage,
DROP COLUMN IF EXISTS timeline_group,
DROP COLUMN IF EXISTS target_year,
DROP COLUMN IF EXISTS parent_goal,
DROP COLUMN IF EXISTS icon,
DROP COLUMN IF EXISTS monthly_sip,
DROP COLUMN IF EXISTS target_age_range;


