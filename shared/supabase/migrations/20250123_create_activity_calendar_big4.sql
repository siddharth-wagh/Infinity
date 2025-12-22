-- Activity Calendar Big 4 System Migration
-- Creates tables for activity_events and reminders with Big 4 types

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create enum types
DO $$ BEGIN
    CREATE TYPE big4_type AS ENUM ('tasks', 'nca', 'ebu', 'touchpoints');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE activity_status AS ENUM ('open', 'done', 'canceled');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE reminder_mode AS ENUM ('call', 'text');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Activity Events Table
CREATE TABLE IF NOT EXISTS activity_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    big4_type big4_type NOT NULL,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    all_day BOOLEAN NOT NULL DEFAULT FALSE,
    status activity_status NOT NULL DEFAULT 'open',
    notes TEXT,
    created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT valid_time_range CHECK (end_time >= start_time)
);

-- Reminders Table
CREATE TABLE IF NOT EXISTS reminders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID NOT NULL REFERENCES activity_events(id) ON DELETE CASCADE,
    mode reminder_mode NOT NULL,
    remind_at TIMESTAMPTZ NOT NULL,
    all_day BOOLEAN NOT NULL DEFAULT FALSE,
    notes TEXT,
    sent BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_activity_events_created_by ON activity_events(created_by);
CREATE INDEX IF NOT EXISTS idx_activity_events_big4_type ON activity_events(big4_type);
CREATE INDEX IF NOT EXISTS idx_activity_events_status ON activity_events(status);
CREATE INDEX IF NOT EXISTS idx_activity_events_start_time ON activity_events(start_time);
CREATE INDEX IF NOT EXISTS idx_activity_events_end_time ON activity_events(end_time);
CREATE INDEX IF NOT EXISTS idx_activity_events_all_day ON activity_events(all_day);
CREATE INDEX IF NOT EXISTS idx_reminders_event_id ON reminders(event_id);
CREATE INDEX IF NOT EXISTS idx_reminders_remind_at ON reminders(remind_at);
CREATE INDEX IF NOT EXISTS idx_reminders_sent ON reminders(sent);

-- Drop existing policies if they exist (for re-running migration)
DROP POLICY IF EXISTS "Users can view own activity events" ON activity_events;
DROP POLICY IF EXISTS "Users can create own activity events" ON activity_events;
DROP POLICY IF EXISTS "Users can update own activity events" ON activity_events;
DROP POLICY IF EXISTS "Users can delete own activity events" ON activity_events;
DROP POLICY IF EXISTS "Users can view own reminders" ON reminders;
DROP POLICY IF EXISTS "Users can create own reminders" ON reminders;
DROP POLICY IF EXISTS "Users can update own reminders" ON reminders;
DROP POLICY IF EXISTS "Users can delete own reminders" ON reminders;

-- RLS Policies
ALTER TABLE activity_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;

-- Activity Events: Users can only see/modify their own records
CREATE POLICY "Users can view own activity events" ON activity_events
    FOR SELECT USING (auth.uid() = created_by);

CREATE POLICY "Users can create own activity events" ON activity_events
    FOR INSERT WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Users can update own activity events" ON activity_events
    FOR UPDATE USING (auth.uid() = created_by);

CREATE POLICY "Users can delete own activity events" ON activity_events
    FOR DELETE USING (auth.uid() = created_by);

-- Reminders: Users can only see/modify reminders for their own events
CREATE POLICY "Users can view own reminders" ON reminders
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM activity_events
            WHERE activity_events.id = reminders.event_id
            AND activity_events.created_by = auth.uid()
        )
    );

CREATE POLICY "Users can create own reminders" ON reminders
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM activity_events
            WHERE activity_events.id = reminders.event_id
            AND activity_events.created_by = auth.uid()
        )
    );

CREATE POLICY "Users can update own reminders" ON reminders
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM activity_events
            WHERE activity_events.id = reminders.event_id
            AND activity_events.created_by = auth.uid()
        )
    );

CREATE POLICY "Users can delete own reminders" ON reminders
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM activity_events
            WHERE activity_events.id = reminders.event_id
            AND activity_events.created_by = auth.uid()
        )
    );

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_activity_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for updated_at
CREATE TRIGGER update_activity_events_updated_at
    BEFORE UPDATE ON activity_events
    FOR EACH ROW
    EXECUTE FUNCTION update_activity_updated_at_column();

CREATE TRIGGER update_reminders_updated_at
    BEFORE UPDATE ON reminders
    FOR EACH ROW
    EXECUTE FUNCTION update_activity_updated_at_column();



















