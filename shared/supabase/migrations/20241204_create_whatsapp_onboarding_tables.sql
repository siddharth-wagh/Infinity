-- ============================================================================
-- WHATSAPP ONBOARDING SYSTEM
-- Collect client information through conversational WhatsApp forms
-- ============================================================================

-- ============================================================================
-- 1. ONBOARDING TEMPLATES (Form definitions)
-- ============================================================================
CREATE TABLE IF NOT EXISTS wa_onboarding_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    mfd_user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,  -- NULL = system template
    
    name TEXT NOT NULL,
    slug TEXT NOT NULL,
    description TEXT,
    category TEXT DEFAULT 'general',  -- 'kyc', 'goals', 'risk', 'family', 'general'
    
    -- Form configuration (JSON array of questions)
    questions JSONB NOT NULL DEFAULT '[]'::jsonb,
    
    -- Welcome and completion messages
    welcome_message TEXT DEFAULT 'Hi! I''m helping your financial advisor collect some information. Let''s get started! 🚀',
    completion_message TEXT DEFAULT 'Thank you! Your information has been submitted successfully. ✅',
    
    -- Settings
    is_active BOOLEAN DEFAULT true,
    is_system_template BOOLEAN DEFAULT false,
    estimated_time_minutes INTEGER DEFAULT 5,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Default system templates
INSERT INTO wa_onboarding_templates (name, slug, description, category, is_system_template, questions, estimated_time_minutes) VALUES
(
    'New Client Registration',
    'new-client',
    'Collect basic information for new client onboarding',
    'kyc',
    true,
    '[
        {"id": "name", "question": "What is your full name? (as per PAN card)", "type": "text", "required": true, "validation": "name"},
        {"id": "phone", "question": "Please share your mobile number", "type": "phone", "required": true},
        {"id": "email", "question": "What is your email address?", "type": "email", "required": true},
        {"id": "pan", "question": "Please enter your PAN number", "type": "text", "required": true, "validation": "pan"},
        {"id": "dob", "question": "What is your date of birth? (DD/MM/YYYY)", "type": "date", "required": true},
        {"id": "occupation", "question": "What is your occupation?", "type": "choice", "options": ["Salaried", "Self-Employed", "Business Owner", "Professional", "Retired", "Homemaker", "Student"], "required": true},
        {"id": "annual_income", "question": "What is your approximate annual income?", "type": "choice", "options": ["Below 5 Lakhs", "5-10 Lakhs", "10-25 Lakhs", "25-50 Lakhs", "50 Lakhs - 1 Cr", "Above 1 Cr"], "required": true},
        {"id": "city", "question": "Which city do you live in?", "type": "text", "required": true},
        {"id": "existing_investments", "question": "Do you have any existing mutual fund investments?", "type": "choice", "options": ["Yes", "No", "Not sure"], "required": true}
    ]'::jsonb,
    5
),
(
    'Goal Discovery',
    'goal-discovery',
    'Understand client financial goals',
    'goals',
    true,
    '[
        {"id": "primary_goal", "question": "What is your primary financial goal?", "type": "choice", "options": ["Retirement Planning", "Child Education", "Wealth Creation", "House Purchase", "Marriage", "Emergency Fund", "Tax Saving", "Other"], "required": true},
        {"id": "goal_timeline", "question": "When do you want to achieve this goal?", "type": "choice", "options": ["Within 1 year", "1-3 years", "3-5 years", "5-10 years", "10+ years"], "required": true},
        {"id": "target_amount", "question": "What is your target amount for this goal? (in Lakhs)", "type": "number", "required": true},
        {"id": "monthly_savings", "question": "How much can you invest monthly? (in ₹)", "type": "number", "required": true},
        {"id": "existing_savings", "question": "Do you have any existing savings for this goal?", "type": "choice", "options": ["Yes", "No"], "required": true},
        {"id": "existing_amount", "question": "How much have you already saved? (in Lakhs)", "type": "number", "required": false, "condition": {"field": "existing_savings", "value": "Yes"}},
        {"id": "risk_comfort", "question": "Are you comfortable with some fluctuation in your investments for higher returns?", "type": "choice", "options": ["Yes, I understand markets fluctuate", "Prefer stable returns", "Not sure"], "required": true}
    ]'::jsonb,
    4
),
(
    'Risk Profile Assessment',
    'risk-assessment',
    'Determine client risk tolerance',
    'risk',
    true,
    '[
        {"id": "investment_experience", "question": "How long have you been investing?", "type": "choice", "options": ["Never invested before", "Less than 1 year", "1-3 years", "3-5 years", "5+ years"], "required": true},
        {"id": "market_drop_reaction", "question": "If your investment dropped 20% in a month, what would you do?", "type": "choice", "options": ["Sell everything immediately", "Sell some to reduce risk", "Do nothing and wait", "Invest more at lower prices"], "required": true},
        {"id": "return_expectation", "question": "What annual returns do you expect from investments?", "type": "choice", "options": ["6-8% (FD-like)", "8-12% (Moderate)", "12-15% (Good growth)", "15%+ (Aggressive)"], "required": true},
        {"id": "loss_tolerance", "question": "What is the maximum loss you can tolerate in a year?", "type": "choice", "options": ["0% - No loss", "Up to 10%", "Up to 20%", "Up to 30%", "Any amount if long-term gains are good"], "required": true},
        {"id": "income_stability", "question": "How stable is your income?", "type": "choice", "options": ["Very stable (Government/PSU)", "Stable (Private job)", "Somewhat variable", "Highly variable (Business/Freelance)"], "required": true},
        {"id": "emergency_fund", "question": "Do you have an emergency fund covering 6 months expenses?", "type": "choice", "options": ["Yes", "Partially", "No"], "required": true}
    ]'::jsonb,
    3
),
(
    'Family & Dependents',
    'family-info',
    'Collect family and dependent information',
    'family',
    true,
    '[
        {"id": "marital_status", "question": "What is your marital status?", "type": "choice", "options": ["Single", "Married", "Divorced", "Widowed"], "required": true},
        {"id": "spouse_name", "question": "What is your spouse''s name?", "type": "text", "required": false, "condition": {"field": "marital_status", "value": "Married"}},
        {"id": "spouse_working", "question": "Is your spouse working?", "type": "choice", "options": ["Yes", "No"], "required": false, "condition": {"field": "marital_status", "value": "Married"}},
        {"id": "num_children", "question": "How many children do you have?", "type": "choice", "options": ["0", "1", "2", "3", "More than 3"], "required": true},
        {"id": "children_ages", "question": "What are the ages of your children? (comma separated)", "type": "text", "required": false, "condition": {"field": "num_children", "value": ["1", "2", "3", "More than 3"]}},
        {"id": "dependent_parents", "question": "Are your parents financially dependent on you?", "type": "choice", "options": ["Yes, both", "Yes, one parent", "No"], "required": true},
        {"id": "other_dependents", "question": "Any other dependents?", "type": "text", "required": false}
    ]'::jsonb,
    3
),
(
    'Quick Contact',
    'quick-contact',
    'Minimal information for quick lead capture',
    'general',
    true,
    '[
        {"id": "name", "question": "What is your name?", "type": "text", "required": true},
        {"id": "phone", "question": "Your mobile number?", "type": "phone", "required": true},
        {"id": "interest", "question": "What are you interested in?", "type": "choice", "options": ["Mutual Funds", "SIP", "Insurance", "Tax Planning", "Retirement", "General Advice"], "required": true},
        {"id": "preferred_time", "question": "When is a good time to call you?", "type": "choice", "options": ["Morning (9-12)", "Afternoon (12-4)", "Evening (4-7)", "Anytime"], "required": true}
    ]'::jsonb,
    2
)
ON CONFLICT DO NOTHING;

-- ============================================================================
-- 2. ONBOARDING SESSIONS (Active form sessions)
-- ============================================================================
CREATE TABLE IF NOT EXISTS wa_onboarding_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    mfd_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    template_id UUID NOT NULL REFERENCES wa_onboarding_templates(id) ON DELETE CASCADE,
    
    -- Session identification
    session_code TEXT NOT NULL UNIQUE,  -- Short code for URL
    phone_number TEXT,  -- Respondent's WhatsApp number
    
    -- Session state
    status TEXT DEFAULT 'pending',  -- 'pending', 'in_progress', 'completed', 'expired', 'imported'
    current_question_index INTEGER DEFAULT 0,
    
    -- Collected responses (JSON object)
    responses JSONB DEFAULT '{}'::jsonb,
    
    -- Metadata
    respondent_name TEXT,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    expires_at TIMESTAMPTZ DEFAULT (NOW() + INTERVAL '7 days'),
    
    -- Import tracking
    imported_at TIMESTAMPTZ,
    imported_client_id TEXT,
    
    -- Custom greeting from MFD
    custom_greeting TEXT,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_wa_sessions_mfd ON wa_onboarding_sessions(mfd_user_id);
CREATE INDEX IF NOT EXISTS idx_wa_sessions_code ON wa_onboarding_sessions(session_code);
CREATE INDEX IF NOT EXISTS idx_wa_sessions_phone ON wa_onboarding_sessions(phone_number);
CREATE INDEX IF NOT EXISTS idx_wa_sessions_status ON wa_onboarding_sessions(status);

-- ============================================================================
-- 3. MESSAGE LOG (Track all WhatsApp messages)
-- ============================================================================
CREATE TABLE IF NOT EXISTS wa_message_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID REFERENCES wa_onboarding_sessions(id) ON DELETE CASCADE,
    
    direction TEXT NOT NULL,  -- 'inbound', 'outbound'
    phone_number TEXT NOT NULL,
    message_content TEXT,
    message_type TEXT DEFAULT 'text',  -- 'text', 'button', 'list', 'media'
    
    -- WhatsApp message IDs for tracking
    wa_message_id TEXT,
    wa_status TEXT,  -- 'sent', 'delivered', 'read', 'failed'
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_wa_messages_session ON wa_message_log(session_id);
CREATE INDEX IF NOT EXISTS idx_wa_messages_phone ON wa_message_log(phone_number);

-- ============================================================================
-- 4. ONBOARDING LINKS (Shareable links for forms)
-- ============================================================================
CREATE TABLE IF NOT EXISTS wa_onboarding_links (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    mfd_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    template_id UUID NOT NULL REFERENCES wa_onboarding_templates(id) ON DELETE CASCADE,
    
    -- Link configuration
    link_code TEXT NOT NULL UNIQUE,
    name TEXT,  -- Friendly name for this link
    
    -- Custom messages
    pre_filled_greeting TEXT,
    
    -- Usage tracking
    total_clicks INTEGER DEFAULT 0,
    total_completions INTEGER DEFAULT 0,
    
    -- Settings
    is_active BOOLEAN DEFAULT true,
    max_uses INTEGER,  -- NULL = unlimited
    expires_at TIMESTAMPTZ,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_wa_links_mfd ON wa_onboarding_links(mfd_user_id);
CREATE INDEX IF NOT EXISTS idx_wa_links_code ON wa_onboarding_links(link_code);

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE wa_onboarding_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE wa_onboarding_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE wa_message_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE wa_onboarding_links ENABLE ROW LEVEL SECURITY;

-- Templates: System templates visible to all, custom templates to owner
CREATE POLICY "View system templates" ON wa_onboarding_templates
    FOR SELECT USING (is_system_template = true OR auth.uid() = mfd_user_id);

CREATE POLICY "Manage own templates" ON wa_onboarding_templates
    FOR ALL USING (auth.uid() = mfd_user_id);

-- Sessions: Owner only
CREATE POLICY "Manage own sessions" ON wa_onboarding_sessions
    FOR ALL USING (auth.uid() = mfd_user_id);

-- Messages: Session owner
CREATE POLICY "View session messages" ON wa_message_log
    FOR SELECT USING (
        session_id IN (SELECT id FROM wa_onboarding_sessions WHERE mfd_user_id = auth.uid())
    );

-- Links: Owner only
CREATE POLICY "Manage own links" ON wa_onboarding_links
    FOR ALL USING (auth.uid() = mfd_user_id);

-- Service role bypass
CREATE POLICY "Service role access templates" ON wa_onboarding_templates
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Service role access sessions" ON wa_onboarding_sessions
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Service role access messages" ON wa_message_log
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

CREATE POLICY "Service role access links" ON wa_onboarding_links
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');

-- ============================================================================
-- TRIGGERS
-- ============================================================================

CREATE OR REPLACE FUNCTION update_wa_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_wa_templates_updated
    BEFORE UPDATE ON wa_onboarding_templates
    FOR EACH ROW EXECUTE FUNCTION update_wa_updated_at();

CREATE TRIGGER trigger_wa_sessions_updated
    BEFORE UPDATE ON wa_onboarding_sessions
    FOR EACH ROW EXECUTE FUNCTION update_wa_updated_at();

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Generate short session code
CREATE OR REPLACE FUNCTION generate_session_code()
RETURNS TEXT AS $$
DECLARE
    chars TEXT := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    result TEXT := '';
    i INTEGER;
BEGIN
    FOR i IN 1..8 LOOP
        result := result || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    END LOOP;
    RETURN result;
END;
$$ LANGUAGE plpgsql;

-- Comments
COMMENT ON TABLE wa_onboarding_templates IS 'Form templates for WhatsApp onboarding';
COMMENT ON TABLE wa_onboarding_sessions IS 'Active form-filling sessions via WhatsApp';
COMMENT ON TABLE wa_message_log IS 'Log of all WhatsApp messages for onboarding';
COMMENT ON TABLE wa_onboarding_links IS 'Shareable onboarding links';











