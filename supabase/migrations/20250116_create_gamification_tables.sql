-- Create gamification_missions table
CREATE TABLE IF NOT EXISTS gamification_missions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  xp_reward INTEGER NOT NULL DEFAULT 100,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  date TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  category TEXT,
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create gamification_badges table
CREATE TABLE IF NOT EXISTS gamification_badges (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL,
  icon_url TEXT NOT NULL,
  xp_value INTEGER NOT NULL DEFAULT 100,
  is_earned BOOLEAN NOT NULL DEFAULT FALSE,
  earned_at TIMESTAMP WITH TIME ZONE,
  category TEXT,
  requirements JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create user_xp table
CREATE TABLE IF NOT EXISTS user_xp (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  xp_points INTEGER NOT NULL DEFAULT 0,
  level TEXT NOT NULL DEFAULT 'Bronze',
  last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create client_growth_status table
CREATE TABLE IF NOT EXISTS client_growth_status (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  client_id UUID NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('growing', 'stagnant', 'at_risk')),
  aum_change DECIMAL(10,2) NOT NULL DEFAULT 0,
  last_updated TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  reason TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(client_id)
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_gamification_missions_date ON gamification_missions(date);
CREATE INDEX IF NOT EXISTS idx_gamification_missions_completed ON gamification_missions(is_completed);
CREATE INDEX IF NOT EXISTS idx_gamification_badges_earned ON gamification_badges(is_earned);
CREATE INDEX IF NOT EXISTS idx_user_xp_level ON user_xp(level);
CREATE INDEX IF NOT EXISTS idx_client_growth_status ON client_growth_status(status);

-- Enable Row Level Security
ALTER TABLE gamification_missions ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_xp ENABLE ROW LEVEL SECURITY;
ALTER TABLE client_growth_status ENABLE ROW LEVEL SECURITY;

-- Create RLS policies
CREATE POLICY "Users can view their own missions" ON gamification_missions
  FOR SELECT USING (auth.uid() IS NOT NULL);

CREATE POLICY "Users can view all badges" ON gamification_badges
  FOR SELECT USING (auth.uid() IS NOT NULL);

CREATE POLICY "Users can view their own XP" ON user_xp
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own XP" ON user_xp
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own XP" ON user_xp
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view client growth status" ON client_growth_status
  FOR SELECT USING (auth.uid() IS NOT NULL);

-- Insert sample badges
INSERT INTO gamification_badges (name, description, icon_url, xp_value, category) VALUES
  ('Consistency King', 'Complete 7 daily missions in a row', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 100, 'consistency'),
  ('Growth Hacker', 'Increase total AUM by 20% in a month', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 150, 'growth'),
  ('Referral Star', 'Get 5 client referrals in a month', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 200, 'referral'),
  ('Client Hero', 'Help 10 clients reach their financial goals', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 300, 'service'),
  ('SIP Master', 'Successfully upsell SIPs worth ₹1L+ in a month', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 250, 'sales'),
  ('Retention Champion', 'Maintain 95%+ client retention rate', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 180, 'retention')
ON CONFLICT (name) DO NOTHING;

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_gamification_missions_updated_at BEFORE UPDATE ON gamification_missions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_gamification_badges_updated_at BEFORE UPDATE ON gamification_badges
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();



































