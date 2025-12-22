-- Migration to update risk_profile enum values to lowercase
-- This migration updates the existing enum values from title case to lowercase

-- First, add a temporary column to store the lowercase values
ALTER TABLE clients ADD COLUMN risk_profile_temp TEXT;

-- Update the temporary column with lowercase values
UPDATE clients 
SET risk_profile_temp = CASE 
    WHEN risk_profile = 'Conservative' THEN 'conservative'
    WHEN risk_profile = 'Moderately Conservative' THEN 'moderately conservative'
    WHEN risk_profile = 'Moderate' THEN 'moderate'
    WHEN risk_profile = 'Moderately Aggressive' THEN 'moderately aggressive'
    WHEN risk_profile = 'Aggressive' THEN 'aggressive'
    ELSE 'moderate'
END;

-- Drop the old enum type (this will also drop the column temporarily)
DROP TYPE IF EXISTS risk_profile CASCADE;

-- Create the new enum type with lowercase values
CREATE TYPE risk_profile AS ENUM (
    'conservative',
    'moderately conservative', 
    'moderate',
    'moderately aggressive',
    'aggressive'
);

-- Add the column back with the new enum type
ALTER TABLE clients 
ADD COLUMN risk_profile_new risk_profile;

-- Copy the updated data to the new column
UPDATE clients 
SET risk_profile_new = risk_profile_temp::risk_profile;

-- Drop the temporary column and rename the new one
ALTER TABLE clients DROP COLUMN risk_profile_temp;
ALTER TABLE clients DROP COLUMN risk_profile;
ALTER TABLE clients RENAME COLUMN risk_profile_new TO risk_profile;
ALTER TABLE clients ALTER COLUMN risk_profile SET NOT NULL;
