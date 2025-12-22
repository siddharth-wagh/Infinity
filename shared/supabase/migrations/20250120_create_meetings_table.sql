-- Create meetings table for MOM (Moments of Meetings)
CREATE TABLE IF NOT EXISTS meetings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  client_id TEXT NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  summary TEXT NOT NULL,
  date TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  notes TEXT,
  assigned_mfd_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_meetings_client_id ON meetings(client_id);
CREATE INDEX IF NOT EXISTS idx_meetings_date ON meetings(date DESC);
CREATE INDEX IF NOT EXISTS idx_meetings_created_at ON meetings(created_at DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE meetings ENABLE ROW LEVEL SECURITY;

-- Create policy to allow users to read meetings for clients they have access to
CREATE POLICY "Users can view meetings for their clients"
  ON meetings FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM clients 
      WHERE clients.id = meetings.client_id 
      AND clients.assigned_mfd_user_id = auth.uid()
    )
  );

-- Create policy to allow users to insert meetings for their clients
CREATE POLICY "Users can insert meetings for their clients"
  ON meetings FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM clients 
      WHERE clients.id = meetings.client_id 
      AND clients.assigned_mfd_user_id = auth.uid()
    )
  );

-- Create policy to allow users to update meetings for their clients
CREATE POLICY "Users can update meetings for their clients"
  ON meetings FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM clients 
      WHERE clients.id = meetings.client_id 
      AND clients.assigned_mfd_user_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM clients 
      WHERE clients.id = meetings.client_id 
      AND clients.assigned_mfd_user_id = auth.uid()
    )
  );

-- Create policy to allow users to delete meetings for their clients
CREATE POLICY "Users can delete meetings for their clients"
  ON meetings FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM clients 
      WHERE clients.id = meetings.client_id 
      AND clients.assigned_mfd_user_id = auth.uid()
    )
  );

-- Create trigger to automatically set assigned_mfd_user_id on insert
CREATE OR REPLACE FUNCTION set_meeting_assigned_user()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.assigned_mfd_user_id IS NULL THEN
    NEW.assigned_mfd_user_id := auth.uid();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER set_meeting_assigned_user_trigger
  BEFORE INSERT ON meetings
  FOR EACH ROW
  EXECUTE FUNCTION set_meeting_assigned_user();

-- Create trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_meetings_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_meetings_updated_at_trigger
  BEFORE UPDATE ON meetings
  FOR EACH ROW
  EXECUTE FUNCTION update_meetings_updated_at();

