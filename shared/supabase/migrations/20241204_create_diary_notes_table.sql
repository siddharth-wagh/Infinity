-- ============================================================================
-- DIARY NOTES TABLE - Store digitized diary notes with AI insights
-- ============================================================================

-- Create the diary_notes table
CREATE TABLE IF NOT EXISTS diary_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    mfd_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Transcription data
    transcription TEXT NOT NULL,
    cleaned_text TEXT,
    summary TEXT,
    
    -- AI-extracted insights and entities
    insights JSONB DEFAULT '[]'::jsonb,
    detected_clients TEXT[] DEFAULT '{}',
    detected_dates TEXT[] DEFAULT '{}',
    detected_amounts TEXT[] DEFAULT '{}',
    
    -- Metadata
    image_count INTEGER DEFAULT 1,
    image_urls TEXT[] DEFAULT '{}',
    confidence_score DECIMAL(3,2) DEFAULT 0.0,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_diary_notes_mfd_user_id ON diary_notes(mfd_user_id);
CREATE INDEX IF NOT EXISTS idx_diary_notes_created_at ON diary_notes(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_diary_notes_detected_clients ON diary_notes USING gin(detected_clients);

-- Enable RLS
ALTER TABLE diary_notes ENABLE ROW LEVEL SECURITY;

-- RLS Policies: MFDs can only see their own diary notes
CREATE POLICY "Users can view their own diary notes"
    ON diary_notes FOR SELECT
    USING (auth.uid() = mfd_user_id);

CREATE POLICY "Users can insert their own diary notes"
    ON diary_notes FOR INSERT
    WITH CHECK (auth.uid() = mfd_user_id);

CREATE POLICY "Users can update their own diary notes"
    ON diary_notes FOR UPDATE
    USING (auth.uid() = mfd_user_id);

CREATE POLICY "Users can delete their own diary notes"
    ON diary_notes FOR DELETE
    USING (auth.uid() = mfd_user_id);

-- Service role bypass for backend
CREATE POLICY "Service role has full access to diary notes"
    ON diary_notes FOR ALL
    USING (auth.jwt() ->> 'role' = 'service_role');

-- Updated_at trigger
CREATE OR REPLACE FUNCTION update_diary_notes_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_diary_notes_updated_at
    BEFORE UPDATE ON diary_notes
    FOR EACH ROW
    EXECUTE FUNCTION update_diary_notes_updated_at();

-- Comments for documentation
COMMENT ON TABLE diary_notes IS 'Stores digitized physical diary notes with AI-powered transcription and insights';
COMMENT ON COLUMN diary_notes.transcription IS 'Raw OCR-extracted text from diary images';
COMMENT ON COLUMN diary_notes.cleaned_text IS 'AI-cleaned and formatted version of the transcription';
COMMENT ON COLUMN diary_notes.insights IS 'JSON array of AI-generated actionable insights';
COMMENT ON COLUMN diary_notes.confidence_score IS 'OCR confidence score 0.0-1.0';











