-- Table to hold auto reminders for goals
CREATE TABLE IF NOT EXISTS goal_reminders (
    id BIGSERIAL PRIMARY KEY,
    goal_id TEXT REFERENCES goals(id) ON DELETE CASCADE,
    client_name TEXT,
    remind_at DATE NOT NULL,
    sent BOOLEAN DEFAULT FALSE,
    reminder_type TEXT DEFAULT 'auto', -- 'auto' or 'manual'
    reminder_category TEXT DEFAULT 'milestone', -- 'milestone', 'deadline', 'review', 'followup'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes for better performance
CREATE INDEX IF NOT EXISTS idx_goal_reminders_remind_at ON goal_reminders(remind_at);
CREATE INDEX IF NOT EXISTS idx_goal_reminders_sent ON goal_reminders(sent);
CREATE INDEX IF NOT EXISTS idx_goal_reminders_goal_id ON goal_reminders(goal_id);
CREATE INDEX IF NOT EXISTS idx_goal_reminders_category ON goal_reminders(reminder_category);

-- Function to generate reminders for goals
CREATE OR REPLACE FUNCTION generate_goal_reminders()
RETURNS TRIGGER AS $$
BEGIN
    -- Generate reminders relative to target_date
    IF NEW.target_date IS NOT NULL THEN
        -- 1 year before target
        INSERT INTO goal_reminders (goal_id, client_name, remind_at, reminder_type, reminder_category)
        VALUES (NEW.id, (SELECT name FROM clients WHERE id = NEW.client_id LIMIT 1), NEW.target_date - INTERVAL '1 year', 'auto', 'deadline');

        -- 6 months before target
        INSERT INTO goal_reminders (goal_id, client_name, remind_at, reminder_type, reminder_category)
        VALUES (NEW.id, (SELECT name FROM clients WHERE id = NEW.client_id LIMIT 1), NEW.target_date - INTERVAL '6 months', 'auto', 'deadline');

        -- 3 months before target
        INSERT INTO goal_reminders (goal_id, client_name, remind_at, reminder_type, reminder_category)
        VALUES (NEW.id, (SELECT name FROM clients WHERE id = NEW.client_id LIMIT 1), NEW.target_date - INTERVAL '3 months', 'auto', 'deadline');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to call the function whenever a new goal is created
DROP TRIGGER IF EXISTS goal_reminders_trigger ON goals;
CREATE TRIGGER goal_reminders_trigger
AFTER INSERT ON goals
FOR EACH ROW
EXECUTE FUNCTION generate_goal_reminders();

-- Function to generate milestone reminders
CREATE OR REPLACE FUNCTION generate_milestone_reminders()
RETURNS TRIGGER AS $$
BEGIN
    -- Generate reminder 1 week before milestone due date
    IF NEW.date IS NOT NULL THEN
        INSERT INTO goal_reminders (goal_id, client_name, remind_at, reminder_type, reminder_category)
        VALUES (NEW.goal_id, (SELECT name FROM clients c JOIN goals g ON g.client_id=c.id WHERE g.id=NEW.goal_id LIMIT 1), NEW.date - INTERVAL '1 week', 'auto', 'milestone');
        
        -- Generate reminder 1 day before milestone due date
        INSERT INTO goal_reminders (goal_id, client_name, remind_at, reminder_type, reminder_category)
        VALUES (NEW.goal_id, (SELECT name FROM clients c JOIN goals g ON g.client_id=c.id WHERE g.id=NEW.goal_id LIMIT 1), NEW.date - INTERVAL '1 day', 'auto', 'milestone');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to call the function whenever a new milestone is created
DROP TRIGGER IF EXISTS milestone_reminders_trigger ON goal_milestones;
CREATE TRIGGER milestone_reminders_trigger
AFTER INSERT ON goal_milestones
FOR EACH ROW
EXECUTE FUNCTION generate_milestone_reminders();

-- Function to clean up old sent reminders (older than 1 year)
CREATE OR REPLACE FUNCTION cleanup_old_goal_reminders()
RETURNS void AS $$
BEGIN
    DELETE FROM goal_reminders 
    WHERE sent = true 
    AND created_at < NOW() - INTERVAL '1 year';
END;
$$ LANGUAGE plpgsql;

-- Create a scheduled job to clean up old reminders (if pg_cron is available)
-- This would need to be set up in Supabase dashboard
-- SELECT cron.schedule('cleanup-old-goal-reminders', '0 2 * * 0', 'SELECT cleanup_old_goal_reminders();');

-- Backfill: create 1y/6m/3m reminders for existing goals if missing
DO $$
BEGIN
  INSERT INTO goal_reminders (goal_id, remind_at, reminder_type, reminder_category)
  SELECT g.id, g.target_date - INTERVAL '1 year', 'auto', 'deadline'
  FROM goals g
  WHERE g.target_date IS NOT NULL
    AND (g.target_date - INTERVAL '1 year')::date >= CURRENT_DATE
    AND NOT EXISTS (
      SELECT 1 FROM goal_reminders r
      WHERE r.goal_id = g.id AND r.remind_at = (g.target_date - INTERVAL '1 year')::date
    );

  INSERT INTO goal_reminders (goal_id, remind_at, reminder_type, reminder_category)
  SELECT g.id, g.target_date - INTERVAL '6 months', 'auto', 'deadline'
  FROM goals g
  WHERE g.target_date IS NOT NULL
    AND (g.target_date - INTERVAL '6 months')::date >= CURRENT_DATE
    AND NOT EXISTS (
      SELECT 1 FROM goal_reminders r
      WHERE r.goal_id = g.id AND r.remind_at = (g.target_date - INTERVAL '6 months')::date
    );

  INSERT INTO goal_reminders (goal_id, remind_at, reminder_type, reminder_category)
  SELECT g.id, g.target_date - INTERVAL '3 months', 'auto', 'deadline'
  FROM goals g
  WHERE g.target_date IS NOT NULL
    AND (g.target_date - INTERVAL '3 months')::date >= CURRENT_DATE
    AND NOT EXISTS (
      SELECT 1 FROM goal_reminders r
      WHERE r.goal_id = g.id AND r.remind_at = (g.target_date - INTERVAL '3 months')::date
    );
END $$;

-- Add client_name column if upgrading an existing database and backfill
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_schema='public' AND table_name='goal_reminders' AND column_name='client_name'
  ) THEN
    ALTER TABLE public.goal_reminders ADD COLUMN client_name TEXT;
  END IF;

  UPDATE public.goal_reminders r
  SET client_name = c.name
  FROM public.goals g
  JOIN public.clients c ON c.id = g.client_id
  WHERE r.goal_id = g.id AND (r.client_name IS NULL OR r.client_name = '');
END $$;

-- RLS and Policies for Supabase client access
DO $$
BEGIN
  -- Enable RLS (idempotent)
  ALTER TABLE public.goal_reminders ENABLE ROW LEVEL SECURITY;

  -- Drop existing policies if they exist, then create new ones
  DROP POLICY IF EXISTS goal_reminders_read ON public.goal_reminders;
  DROP POLICY IF EXISTS goal_reminders_insert ON public.goal_reminders;
  DROP POLICY IF EXISTS goal_reminders_update ON public.goal_reminders;

  -- Allow read for all authenticated/anon users (adjust as needed)
  CREATE POLICY goal_reminders_read
    ON public.goal_reminders
    FOR SELECT
    USING (true);

  -- Allow insert (manual reminders from app)
  CREATE POLICY goal_reminders_insert
    ON public.goal_reminders
    FOR INSERT
    WITH CHECK (true);

  -- Allow update of sent flag
  CREATE POLICY goal_reminders_update
    ON public.goal_reminders
    FOR UPDATE
    USING (true)
    WITH CHECK (true);
END $$;

