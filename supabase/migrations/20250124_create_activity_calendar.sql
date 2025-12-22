-- Activity Calendar Migration
-- Creates tables for activity events (Big 4: Tasks, NCA, EBU, Touchpoints)

-- Drop existing tables if they exist
DROP TABLE IF EXISTS reminders CASCADE;
DROP TABLE IF EXISTS activity_events CASCADE;

-- Create activity_events table
CREATE TABLE activity_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  big4_type TEXT NOT NULL CHECK (big4_type IN ('tasks', 'nca', 'ebu', 'touchpoints')),
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  all_day BOOLEAN NOT NULL DEFAULT false,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'done', 'canceled')),
  notes TEXT,
  created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create reminders table
CREATE TABLE reminders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES activity_events(id) ON DELETE CASCADE,
  mode TEXT NOT NULL CHECK (mode IN ('call', 'text')),
  remind_at TIMESTAMPTZ NOT NULL,
  all_day BOOLEAN NOT NULL DEFAULT false,
  notes TEXT,
  sent BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create indexes for performance
CREATE INDEX idx_activity_events_created_by ON activity_events(created_by);
CREATE INDEX idx_activity_events_start_time ON activity_events(start_time);
CREATE INDEX idx_activity_events_big4_type ON activity_events(big4_type);
CREATE INDEX idx_activity_events_status ON activity_events(status);
CREATE INDEX idx_reminders_event_id ON reminders(event_id);
CREATE INDEX idx_reminders_remind_at ON reminders(remind_at);

-- Enable Row Level Security
ALTER TABLE activity_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;

-- RLS Policies for activity_events
CREATE POLICY "Users can view their own activity events"
  ON activity_events FOR SELECT
  USING (auth.uid() = created_by);

CREATE POLICY "Users can insert their own activity events"
  ON activity_events FOR INSERT
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Users can update their own activity events"
  ON activity_events FOR UPDATE
  USING (auth.uid() = created_by)
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Users can delete their own activity events"
  ON activity_events FOR DELETE
  USING (auth.uid() = created_by);

-- RLS Policies for reminders
CREATE POLICY "Users can view reminders for their events"
  ON reminders FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM activity_events
      WHERE activity_events.id = reminders.event_id
      AND activity_events.created_by = auth.uid()
    )
  );

CREATE POLICY "Users can insert reminders for their events"
  ON reminders FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM activity_events
      WHERE activity_events.id = reminders.event_id
      AND activity_events.created_by = auth.uid()
    )
  );

CREATE POLICY "Users can update reminders for their events"
  ON reminders FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM activity_events
      WHERE activity_events.id = reminders.event_id
      AND activity_events.created_by = auth.uid()
    )
  );

CREATE POLICY "Users can delete reminders for their events"
  ON reminders FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM activity_events
      WHERE activity_events.id = reminders.event_id
      AND activity_events.created_by = auth.uid()
    )
  );

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to automatically update updated_at
CREATE TRIGGER update_activity_events_updated_at
  BEFORE UPDATE ON activity_events
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();



















