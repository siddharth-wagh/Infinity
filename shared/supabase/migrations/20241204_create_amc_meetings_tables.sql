-- ============================================================================
-- AMC & FUND MANAGER MEETING RECORDER
-- Record, transcribe, and summarize meetings with fund houses
-- ============================================================================

-- ============================================================================
-- 1. AMC MASTER LIST
-- ============================================================================
CREATE TABLE IF NOT EXISTS amc_master (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    short_name TEXT,
    logo_url TEXT,
    website TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert popular AMCs
INSERT INTO amc_master (name, short_name) VALUES
    ('SBI Mutual Fund', 'SBI MF'),
    ('HDFC Mutual Fund', 'HDFC MF'),
    ('ICICI Prudential Mutual Fund', 'ICICI Pru MF'),
    ('Axis Mutual Fund', 'Axis MF'),
    ('Kotak Mahindra Mutual Fund', 'Kotak MF'),
    ('Aditya Birla Sun Life Mutual Fund', 'ABSL MF'),
    ('Nippon India Mutual Fund', 'Nippon MF'),
    ('UTI Mutual Fund', 'UTI MF'),
    ('DSP Mutual Fund', 'DSP MF'),
    ('Tata Mutual Fund', 'Tata MF'),
    ('Mirae Asset Mutual Fund', 'Mirae MF'),
    ('Franklin Templeton Mutual Fund', 'Franklin MF'),
    ('IDFC Mutual Fund', 'IDFC MF'),
    ('Sundaram Mutual Fund', 'Sundaram MF'),
    ('Motilal Oswal Mutual Fund', 'Motilal MF'),
    ('PPFAS Mutual Fund', 'PPFAS MF'),
    ('Quant Mutual Fund', 'Quant MF'),
    ('Edelweiss Mutual Fund', 'Edelweiss MF'),
    ('Canara Robeco Mutual Fund', 'Canara MF'),
    ('L&T Mutual Fund', 'L&T MF'),
    ('Invesco Mutual Fund', 'Invesco MF'),
    ('PGIM India Mutual Fund', 'PGIM MF'),
    ('Bandhan Mutual Fund', 'Bandhan MF'),
    ('Mahindra Manulife Mutual Fund', 'Mahindra MF'),
    ('ITI Mutual Fund', 'ITI MF'),
    ('Other', 'Other')
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- 2. AMC MEETINGS
-- ============================================================================
CREATE TABLE IF NOT EXISTS amc_meetings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    mfd_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Meeting details
    title TEXT NOT NULL,
    amc_id UUID REFERENCES amc_master(id),
    amc_name TEXT,  -- For quick reference or custom AMC
    
    -- People
    fund_manager_name TEXT,
    fund_manager_designation TEXT,
    attendees TEXT[],  -- Other attendees
    
    -- Meeting info
    meeting_type TEXT DEFAULT 'general',  -- 'general', 'nfo', 'review', 'training', 'webinar', 'one_on_one'
    meeting_date TIMESTAMPTZ NOT NULL,
    duration_minutes INTEGER,
    location TEXT,  -- 'virtual', 'office', 'amc_office', etc.
    
    -- Content
    raw_transcript TEXT,
    summary TEXT,
    key_points JSONB DEFAULT '[]'::jsonb,  -- Array of key takeaways
    fund_insights JSONB DEFAULT '[]'::jsonb,  -- Fund-specific insights
    action_items JSONB DEFAULT '[]'::jsonb,  -- Follow-up actions
    
    -- Related funds discussed
    funds_discussed TEXT[],
    fund_categories TEXT[],  -- 'equity', 'debt', 'hybrid', 'thematic', etc.
    
    -- Tags and organization
    tags TEXT[] DEFAULT '{}',
    is_starred BOOLEAN DEFAULT false,
    
    -- Audio recording
    audio_url TEXT,
    audio_duration_seconds INTEGER,
    
    -- Metadata
    source TEXT DEFAULT 'recording',  -- 'recording', 'manual', 'import'
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_amc_meetings_mfd ON amc_meetings(mfd_user_id);
CREATE INDEX IF NOT EXISTS idx_amc_meetings_amc ON amc_meetings(amc_id);
CREATE INDEX IF NOT EXISTS idx_amc_meetings_date ON amc_meetings(meeting_date DESC);
CREATE INDEX IF NOT EXISTS idx_amc_meetings_type ON amc_meetings(meeting_type);
CREATE INDEX IF NOT EXISTS idx_amc_meetings_starred ON amc_meetings(is_starred) WHERE is_starred = true;
CREATE INDEX IF NOT EXISTS idx_amc_meetings_tags ON amc_meetings USING gin(tags);
CREATE INDEX IF NOT EXISTS idx_amc_meetings_funds ON amc_meetings USING gin(funds_discussed);

-- Full text search
CREATE INDEX IF NOT EXISTS idx_amc_meetings_search ON amc_meetings 
    USING gin(to_tsvector('english', COALESCE(title, '') || ' ' || COALESCE(summary, '') || ' ' || COALESCE(raw_transcript, '')));

-- ============================================================================
-- 3. MEETING ATTACHMENTS
-- ============================================================================
CREATE TABLE IF NOT EXISTS amc_meeting_attachments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    meeting_id UUID NOT NULL REFERENCES amc_meetings(id) ON DELETE CASCADE,
    
    file_name TEXT NOT NULL,
    file_type TEXT,  -- 'pdf', 'ppt', 'image', 'document'
    file_url TEXT NOT NULL,
    file_size_bytes INTEGER,
    
    description TEXT,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_meeting_attachments ON amc_meeting_attachments(meeting_id);

-- ============================================================================
-- 4. MEETING NOTES (Additional notes added later)
-- ============================================================================
CREATE TABLE IF NOT EXISTS amc_meeting_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    meeting_id UUID NOT NULL REFERENCES amc_meetings(id) ON DELETE CASCADE,
    
    content TEXT NOT NULL,
    note_type TEXT DEFAULT 'general',  -- 'general', 'follow_up', 'client_relevant', 'personal'
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_meeting_notes ON amc_meeting_notes(meeting_id);

-- ============================================================================
-- 5. FUND MANAGER CONTACTS
-- ============================================================================
CREATE TABLE IF NOT EXISTS fund_manager_contacts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    mfd_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    
    name TEXT NOT NULL,
    designation TEXT,
    amc_id UUID REFERENCES amc_master(id),
    amc_name TEXT,
    
    phone TEXT,
    email TEXT,
    linkedin TEXT,
    
    notes TEXT,
    last_interaction_date TIMESTAMPTZ,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fm_contacts_mfd ON fund_manager_contacts(mfd_user_id);

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE amc_meetings ENABLE ROW LEVEL SECURITY;
ALTER TABLE amc_meeting_attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE amc_meeting_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE fund_manager_contacts ENABLE ROW LEVEL SECURITY;

-- AMC Master: Everyone can read
ALTER TABLE amc_master ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view AMCs" ON amc_master FOR SELECT USING (true);

-- Meetings: Owner only
CREATE POLICY "Users manage their meetings" ON amc_meetings
    FOR ALL USING (auth.uid() = mfd_user_id);

-- Attachments: Via meeting ownership
CREATE POLICY "Users manage their attachments" ON amc_meeting_attachments
    FOR ALL USING (
        meeting_id IN (SELECT id FROM amc_meetings WHERE mfd_user_id = auth.uid())
    );

-- Notes: Via meeting ownership
CREATE POLICY "Users manage their notes" ON amc_meeting_notes
    FOR ALL USING (
        meeting_id IN (SELECT id FROM amc_meetings WHERE mfd_user_id = auth.uid())
    );

-- FM Contacts: Owner only
CREATE POLICY "Users manage their FM contacts" ON fund_manager_contacts
    FOR ALL USING (auth.uid() = mfd_user_id);

-- Service role bypass
CREATE POLICY "Service role meetings" ON amc_meetings
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Service role attachments" ON amc_meeting_attachments
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Service role notes" ON amc_meeting_notes
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- ============================================================================
-- TRIGGERS
-- ============================================================================

CREATE OR REPLACE FUNCTION update_amc_meeting_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_amc_meeting_updated
    BEFORE UPDATE ON amc_meetings
    FOR EACH ROW EXECUTE FUNCTION update_amc_meeting_timestamp();

-- ============================================================================
-- COMMENTS
-- ============================================================================
COMMENT ON TABLE amc_meetings IS 'Recorded and summarized meetings with AMC fund managers';
COMMENT ON TABLE amc_master IS 'Master list of Asset Management Companies';
COMMENT ON TABLE fund_manager_contacts IS 'MFD contact book for fund managers';











