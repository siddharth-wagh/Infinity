-- Add fields for Child Education Plan grouping
ALTER TABLE goals 
ADD COLUMN IF NOT EXISTS stage TEXT,
ADD COLUMN IF NOT EXISTS timeline_group UUID,
ADD COLUMN IF NOT EXISTS target_year INTEGER,
ADD COLUMN IF NOT EXISTS parent_goal TEXT,
ADD COLUMN IF NOT EXISTS icon TEXT,
ADD COLUMN IF NOT EXISTS monthly_sip NUMERIC,
ADD COLUMN IF NOT EXISTS target_age_range TEXT;

-- Create index for timeline_group to efficiently query grouped goals
CREATE INDEX IF NOT EXISTS idx_goals_timeline_group ON goals(timeline_group);

-- Add comment for documentation
COMMENT ON COLUMN goals.stage IS 'Education stage name (e.g., "8th-10th Grade", "11th-12th Grade", "Graduation", "Post Graduation")';
COMMENT ON COLUMN goals.timeline_group IS 'UUID shared by all goals in the same Child Education Plan group';
COMMENT ON COLUMN goals.target_year IS 'Target year calculated from child age and stage start age';
COMMENT ON COLUMN goals.parent_goal IS 'Parent goal name (e.g., "Child Education Plan")';
COMMENT ON COLUMN goals.icon IS 'Emoji icon for the goal (e.g., "🎒", "🏫", "🎓", "🎯")';
COMMENT ON COLUMN goals.monthly_sip IS 'Monthly SIP required for this goal';
COMMENT ON COLUMN goals.target_age_range IS 'Target age range (e.g., "13-15", "16-17")';


