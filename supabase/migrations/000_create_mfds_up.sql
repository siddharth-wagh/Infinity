-- Create mfds table for MFD profiles
CREATE TABLE IF NOT EXISTS mfds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    address TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_active BOOLEAN DEFAULT true
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_mfds_user_id ON mfds(user_id);
CREATE INDEX IF NOT EXISTS idx_mfds_email ON mfds(email);

-- Enable RLS
ALTER TABLE mfds ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Users can only see their own MFD profile
CREATE POLICY "Users can view own mfd profile" ON mfds
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own mfd profile" ON mfds
    FOR UPDATE USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- Function to automatically update updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_mfds_updated_at BEFORE UPDATE ON mfds
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

