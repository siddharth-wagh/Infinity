-- Activity Calendar System Migration
-- Creates tables for calendars and events with full Google Calendar-like functionality

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Calendars Table
CREATE TABLE IF NOT EXISTS calendars (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    color TEXT NOT NULL DEFAULT '#4285F4', -- Google Calendar blue default
    owner_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    description TEXT,
    is_shared BOOLEAN NOT NULL DEFAULT FALSE,
    shared_with JSONB DEFAULT '[]'::jsonb, -- Array of user IDs
    is_visible BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Events Table
-- Drop table if it exists without calendar_id (for re-running migration)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = 'public' 
        AND table_name = 'events'
    ) AND NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'events' 
        AND column_name = 'calendar_id'
    ) THEN
        DROP TABLE IF EXISTS events CASCADE;
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    all_day BOOLEAN NOT NULL DEFAULT FALSE,
    location TEXT,
    color TEXT NOT NULL DEFAULT '#4285F4',
    calendar_id UUID NOT NULL REFERENCES calendars(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    participants JSONB DEFAULT '[]'::jsonb, -- Array of {email, name, status}
    recurrence_rule TEXT, -- RRULE format (e.g., "FREQ=DAILY;INTERVAL=1")
    reminders JSONB DEFAULT '[]'::jsonb, -- Array of {type: 'popup'|'email'|'notification', minutes: 15}
    google_event_id TEXT, -- For Google Calendar sync
    google_calendar_id TEXT, -- For Google Calendar sync
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT valid_time_range CHECK (end_time >= start_time)
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_events_calendar_id ON events(calendar_id);
CREATE INDEX IF NOT EXISTS idx_events_user_id ON events(user_id);
CREATE INDEX IF NOT EXISTS idx_events_start_time ON events(start_time);
CREATE INDEX IF NOT EXISTS idx_events_end_time ON events(end_time);
CREATE INDEX IF NOT EXISTS idx_calendars_owner_id ON calendars(owner_id);
CREATE INDEX IF NOT EXISTS idx_events_google_event_id ON events(google_event_id) WHERE google_event_id IS NOT NULL;

-- Drop existing policies if they exist (for re-running migration)
DROP POLICY IF EXISTS "Users can view own calendars" ON calendars;
DROP POLICY IF EXISTS "Users can create own calendars" ON calendars;
DROP POLICY IF EXISTS "Users can update own calendars" ON calendars;
DROP POLICY IF EXISTS "Users can delete own calendars" ON calendars;
DROP POLICY IF EXISTS "Users can view accessible events" ON events;
DROP POLICY IF EXISTS "Users can create events in accessible calendars" ON events;
DROP POLICY IF EXISTS "Users can update own events" ON events;
DROP POLICY IF EXISTS "Users can delete own events" ON events;

-- RLS Policies
ALTER TABLE calendars ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;

-- Calendars: Users can view their own calendars and shared calendars
CREATE POLICY "Users can view own calendars" ON calendars
    FOR SELECT USING (
        auth.uid() = owner_id OR 
        auth.uid()::text = ANY(
            SELECT jsonb_array_elements_text(shared_with)
        )
    );

CREATE POLICY "Users can create own calendars" ON calendars
    FOR INSERT WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "Users can update own calendars" ON calendars
    FOR UPDATE USING (auth.uid() = owner_id);

CREATE POLICY "Users can delete own calendars" ON calendars
    FOR DELETE USING (auth.uid() = owner_id);

-- Events: Users can view events in calendars they have access to
CREATE POLICY "Users can view accessible events" ON events
    FOR SELECT USING (
        auth.uid() = user_id OR
        EXISTS (
            SELECT 1 FROM calendars
            WHERE calendars.id = events.calendar_id
            AND (
                calendars.owner_id = auth.uid() OR 
                auth.uid()::text = ANY(
                    SELECT jsonb_array_elements_text(calendars.shared_with)
                )
            )
        )
    );

CREATE POLICY "Users can create events in accessible calendars" ON events
    FOR INSERT WITH CHECK (
        auth.uid() = user_id AND
        EXISTS (
            SELECT 1 FROM calendars
            WHERE calendars.id = events.calendar_id
            AND (
                calendars.owner_id = auth.uid() OR 
                auth.uid()::text = ANY(
                    SELECT jsonb_array_elements_text(calendars.shared_with)
                )
            )
        )
    );

CREATE POLICY "Users can update own events" ON events
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own events" ON events
    FOR DELETE USING (auth.uid() = user_id);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for updated_at
CREATE TRIGGER update_calendars_updated_at
    BEFORE UPDATE ON calendars
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_events_updated_at
    BEFORE UPDATE ON events
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Create default calendar for existing users
INSERT INTO calendars (name, color, owner_id, description)
SELECT 
    'My Calendar',
    '#4285F4',
    id,
    'Default calendar'
FROM auth.users
WHERE NOT EXISTS (
    SELECT 1 FROM calendars WHERE calendars.owner_id = auth.users.id
);

