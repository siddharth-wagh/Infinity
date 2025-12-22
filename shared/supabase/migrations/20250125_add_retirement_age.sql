-- Add retirement_age column to clients table
ALTER TABLE clients
ADD COLUMN IF NOT EXISTS retirement_age INTEGER DEFAULT 60;

-- Add comment for documentation
COMMENT ON COLUMN clients.retirement_age IS 'Standard retirement age in years (default: 60)';



















