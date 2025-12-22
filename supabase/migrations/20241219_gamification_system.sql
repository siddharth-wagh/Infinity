-- Gamification System Migration
-- Creates tables for missions, badges, XP tracking, and opportunities

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Gamification Missions Table
CREATE TABLE IF NOT EXISTS gamification_missions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT,
    xp_reward INTEGER NOT NULL DEFAULT 100,
    type TEXT NOT NULL DEFAULT 'daily' CHECK (type IN ('daily', 'weekly', 'special')),
    due_date TIMESTAMPTZ,
    priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    progress INTEGER NOT NULL DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    category TEXT,
    criteria JSONB,
    metadata JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Gamification Badges Table
CREATE TABLE IF NOT EXISTS gamification_badges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    description TEXT NOT NULL,
    icon_url TEXT,
    xp_value INTEGER NOT NULL DEFAULT 100,
    is_earned BOOLEAN NOT NULL DEFAULT FALSE,
    earned_at TIMESTAMPTZ,
    category TEXT,
    requirements JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- User XP Table
CREATE TABLE IF NOT EXISTS user_xp (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    xp_points INTEGER NOT NULL DEFAULT 0,
    level TEXT NOT NULL DEFAULT 'Bronze' CHECK (level IN ('Bronze', 'Silver', 'Gold', 'Platinum', 'Diamond')),
    last_updated TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Opportunities Table
CREATE TABLE IF NOT EXISTS opportunities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID NOT NULL,
    client_name TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    potential_value DECIMAL(15,2) NOT NULL DEFAULT 0,
    priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    status TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'contacted', 'in_progress', 'completed', 'lost')),
    type TEXT NOT NULL DEFAULT 'sip_increase' CHECK (type IN ('sip_increase', 'new_investment', 'portfolio_rebalance', 'insurance')),
    due_date TIMESTAMPTZ,
    current_aum DECIMAL(15,2) NOT NULL DEFAULT 0,
    last_touchpoint TEXT,
    last_contact_date TIMESTAMPTZ,
    metadata JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mock Tasks Table
CREATE TABLE IF NOT EXISTS mock_tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT,
    client_name TEXT NOT NULL,
    type TEXT NOT NULL DEFAULT 'follow_up' CHECK (type IN ('follow_up', 'sip_increase', 'portfolio_review', 'insurance')),
    xp_reward INTEGER NOT NULL DEFAULT 25,
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    priority TEXT NOT NULL DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    due_date TIMESTAMPTZ,
    metadata JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Mission History Table (for tracking completed missions)
CREATE TABLE IF NOT EXISTS mission_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    mission_id UUID NOT NULL REFERENCES gamification_missions(id) ON DELETE CASCADE,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    xp_earned INTEGER NOT NULL,
    metadata JSONB
);

-- Badge History Table (for tracking earned badges)
CREATE TABLE IF NOT EXISTS badge_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    badge_id UUID NOT NULL REFERENCES gamification_badges(id) ON DELETE CASCADE,
    earned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    xp_earned INTEGER NOT NULL,
    metadata JSONB
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_gamification_missions_type ON gamification_missions(type);
CREATE INDEX IF NOT EXISTS idx_gamification_missions_due_date ON gamification_missions(due_date);
CREATE INDEX IF NOT EXISTS idx_gamification_missions_completed ON gamification_missions(is_completed);
CREATE INDEX IF NOT EXISTS idx_gamification_badges_earned ON gamification_badges(is_earned);
CREATE INDEX IF NOT EXISTS idx_gamification_badges_category ON gamification_badges(category);
CREATE INDEX IF NOT EXISTS idx_opportunities_status ON opportunities(status);
CREATE INDEX IF NOT EXISTS idx_opportunities_priority ON opportunities(priority);
CREATE INDEX IF NOT EXISTS idx_opportunities_type ON opportunities(type);
CREATE INDEX IF NOT EXISTS idx_mock_tasks_completed ON mock_tasks(is_completed);
CREATE INDEX IF NOT EXISTS idx_mock_tasks_type ON mock_tasks(type);
CREATE INDEX IF NOT EXISTS idx_mission_history_user_id ON mission_history(user_id);
CREATE INDEX IF NOT EXISTS idx_mission_history_completed_at ON mission_history(completed_at);
CREATE INDEX IF NOT EXISTS idx_badge_history_user_id ON badge_history(user_id);
CREATE INDEX IF NOT EXISTS idx_badge_history_earned_at ON badge_history(earned_at);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_gamification_missions_updated_at BEFORE UPDATE ON gamification_missions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_gamification_badges_updated_at BEFORE UPDATE ON gamification_badges FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_opportunities_updated_at BEFORE UPDATE ON opportunities FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_mock_tasks_updated_at BEFORE UPDATE ON mock_tasks FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Enable Row Level Security (RLS)
ALTER TABLE gamification_missions ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_xp ENABLE ROW LEVEL SECURITY;
ALTER TABLE opportunities ENABLE ROW LEVEL SECURITY;
ALTER TABLE mock_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE mission_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE badge_history ENABLE ROW LEVEL SECURITY;

-- Create RLS policies
-- Missions: Users can read all missions, but only admins can modify
CREATE POLICY "Missions are viewable by everyone" ON gamification_missions FOR SELECT USING (true);
CREATE POLICY "Only admins can modify missions" ON gamification_missions FOR ALL USING (
    EXISTS (
        SELECT 1 FROM mfd_admin_users 
        WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Badges: Users can read all badges, but only admins can modify
CREATE POLICY "Badges are viewable by everyone" ON gamification_badges FOR SELECT USING (true);
CREATE POLICY "Only admins can modify badges" ON gamification_badges FOR ALL USING (
    EXISTS (
        SELECT 1 FROM mfd_admin_users 
        WHERE user_id = auth.uid() AND is_active = true
    )
);

-- User XP: Users can only access their own XP
CREATE POLICY "Users can view their own XP" ON user_xp FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update their own XP" ON user_xp FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own XP" ON user_xp FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Opportunities: Users can read all opportunities, but only admins can modify
CREATE POLICY "Opportunities are viewable by everyone" ON opportunities FOR SELECT USING (true);
CREATE POLICY "Only admins can modify opportunities" ON opportunities FOR ALL USING (
    EXISTS (
        SELECT 1 FROM mfd_admin_users 
        WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Mock Tasks: Users can read all mock tasks, but only admins can modify
CREATE POLICY "Mock tasks are viewable by everyone" ON mock_tasks FOR SELECT USING (true);
CREATE POLICY "Only admins can modify mock tasks" ON mock_tasks FOR ALL USING (
    EXISTS (
        SELECT 1 FROM mfd_admin_users 
        WHERE user_id = auth.uid() AND is_active = true
    )
);

-- Mission History: Users can only access their own history
CREATE POLICY "Users can view their own mission history" ON mission_history FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own mission history" ON mission_history FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Badge History: Users can only access their own history
CREATE POLICY "Users can view their own badge history" ON badge_history FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert their own badge history" ON badge_history FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Create functions for gamification operations
CREATE OR REPLACE FUNCTION award_xp(user_uuid UUID, xp_amount INTEGER)
RETURNS VOID AS $$
DECLARE
    current_xp INTEGER;
    new_xp INTEGER;
    new_level TEXT;
BEGIN
    -- Get current XP
    SELECT COALESCE(xp_points, 0) INTO current_xp FROM user_xp WHERE user_id = user_uuid;
    
    -- Calculate new XP
    new_xp := current_xp + xp_amount;
    
    -- Determine new level
    new_level := CASE
        WHEN new_xp >= 10000 THEN 'Diamond'
        WHEN new_xp >= 5000 THEN 'Platinum'
        WHEN new_xp >= 2500 THEN 'Gold'
        WHEN new_xp >= 1000 THEN 'Silver'
        ELSE 'Bronze'
    END;
    
    -- Update or insert user XP
    INSERT INTO user_xp (user_id, xp_points, level, last_updated)
    VALUES (user_uuid, new_xp, new_level, NOW())
    ON CONFLICT (user_id) 
    DO UPDATE SET 
        xp_points = new_xp,
        level = new_level,
        last_updated = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to complete a mission
CREATE OR REPLACE FUNCTION complete_mission(mission_uuid UUID, user_uuid UUID)
RETURNS VOID AS $$
DECLARE
    mission_record RECORD;
BEGIN
    -- Get mission details
    SELECT * INTO mission_record FROM gamification_missions WHERE id = mission_uuid;
    
    -- Check if mission exists
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Mission not found';
    END IF;
    
    -- Check if already completed
    IF mission_record.is_completed THEN
        RAISE EXCEPTION 'Mission already completed';
    END IF;
    
    -- Mark mission as completed
    UPDATE gamification_missions 
    SET is_completed = TRUE, progress = 100, updated_at = NOW()
    WHERE id = mission_uuid;
    
    -- Award XP
    PERFORM award_xp(user_uuid, mission_record.xp_reward);
    
    -- Record in mission history
    INSERT INTO mission_history (user_id, mission_id, completed_at, xp_earned)
    VALUES (user_uuid, mission_uuid, NOW(), mission_record.xp_reward);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to earn a badge
CREATE OR REPLACE FUNCTION earn_badge(badge_uuid UUID, user_uuid UUID)
RETURNS VOID AS $$
DECLARE
    badge_record RECORD;
BEGIN
    -- Get badge details
    SELECT * INTO badge_record FROM gamification_badges WHERE id = badge_uuid;
    
    -- Check if badge exists
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Badge not found';
    END IF;
    
    -- Check if already earned
    IF badge_record.is_earned THEN
        RAISE EXCEPTION 'Badge already earned';
    END IF;
    
    -- Mark badge as earned
    UPDATE gamification_badges 
    SET is_earned = TRUE, earned_at = NOW(), updated_at = NOW()
    WHERE id = badge_uuid;
    
    -- Award XP
    PERFORM award_xp(user_uuid, badge_record.xp_value);
    
    -- Record in badge history
    INSERT INTO badge_history (user_id, badge_id, earned_at, xp_earned)
    VALUES (user_uuid, badge_uuid, NOW(), badge_record.xp_value);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get user's current level info
CREATE OR REPLACE FUNCTION get_user_level_info(user_uuid UUID)
RETURNS TABLE(
    current_level TEXT,
    current_xp INTEGER,
    next_level TEXT,
    xp_to_next INTEGER,
    progress_percentage DECIMAL
) AS $$
DECLARE
    user_xp INTEGER;
    user_level TEXT;
    next_level_xp INTEGER;
    current_level_xp INTEGER;
BEGIN
    -- Get user's current XP and level
    SELECT COALESCE(xp_points, 0), level INTO user_xp, user_level 
    FROM user_xp WHERE user_id = user_uuid;
    
    -- Calculate level thresholds
    current_level_xp := CASE user_level
        WHEN 'Bronze' THEN 0
        WHEN 'Silver' THEN 1000
        WHEN 'Gold' THEN 2500
        WHEN 'Platinum' THEN 5000
        WHEN 'Diamond' THEN 10000
        ELSE 0
    END;
    
    next_level_xp := CASE user_level
        WHEN 'Bronze' THEN 1000
        WHEN 'Silver' THEN 2500
        WHEN 'Gold' THEN 5000
        WHEN 'Platinum' THEN 10000
        WHEN 'Diamond' THEN 10000
        ELSE 1000
    END;
    
    -- Return level info
    RETURN QUERY SELECT
        user_level,
        user_xp,
        CASE 
            WHEN user_level = 'Diamond' THEN 'Max'
            WHEN user_level = 'Bronze' THEN 'Silver'
            WHEN user_level = 'Silver' THEN 'Gold'
            WHEN user_level = 'Gold' THEN 'Platinum'
            WHEN user_level = 'Platinum' THEN 'Diamond'
            ELSE 'Unknown'
        END,
        GREATEST(0, next_level_xp - user_xp),
        CASE 
            WHEN next_level_xp = current_level_xp THEN 100.0
            ELSE ((user_xp - current_level_xp)::DECIMAL / (next_level_xp - current_level_xp)) * 100.0
        END;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
































