-- Add importance column to recycle bin table
ALTER TABLE recycle_bin ADD COLUMN IF NOT EXISTS is_important BOOLEAN DEFAULT FALSE;

-- Add index for important items
CREATE INDEX IF NOT EXISTS idx_recycle_bin_is_important ON recycle_bin(is_important);

-- Update existing items to not be important by default
UPDATE recycle_bin SET is_important = FALSE WHERE is_important IS NULL;

