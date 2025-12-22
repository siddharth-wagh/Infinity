-- Add persistent priority columns to EBU table
-- This enables storing manual priority and reason, so dashboard can query them

ALTER TABLE ebu
  ADD COLUMN IF NOT EXISTS is_priority boolean DEFAULT false,
  ADD COLUMN IF NOT EXISTS calculated_priority integer DEFAULT 50,
  ADD COLUMN IF NOT EXISTS priority_reason text;

-- Helpful index for filtering priority items fast
CREATE INDEX IF NOT EXISTS idx_ebu_is_priority ON ebu(is_priority);

-- Verify
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'ebu' AND column_name IN ('is_priority','calculated_priority','priority_reason')
ORDER BY column_name;









































