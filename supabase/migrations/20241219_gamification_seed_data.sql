-- Gamification System Seed Data
-- Populates the gamification tables with sample data for testing and demonstration

-- Insert sample missions
INSERT INTO gamification_missions (id, title, description, xp_reward, type, due_date, priority, progress, is_completed, category) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'Call 3 clients with SIP top-up opportunities worth ₹18,000', 'Identify and call 3 clients today who can increase SIPs. Target ₹18,000', 100, 'daily', NOW() + INTERVAL '1 day', 'high', 33, false, 'sales'),
('550e8400-e29b-41d4-a716-446655440002', 'Rebalance 5 at-risk portfolios', 'Review allocations and propose switches for clients in red status', 150, 'weekly', NOW() + INTERVAL '7 days', 'medium', 0, false, 'portfolio'),
('550e8400-e29b-41d4-a716-446655440003', 'Follow up with 5 dormant clients', 'Reach out to clients who haven''t been contacted in 30+ days', 75, 'daily', NOW() - INTERVAL '1 day', 'medium', 100, true, 'follow_up'),
('550e8400-e29b-41d4-a716-446655440004', 'Send birthday wishes to 2 clients', 'Wish happy birthday to clients celebrating today', 50, 'daily', NOW(), 'low', 0, false, 'relationship'),
('550e8400-e29b-41d4-a716-446655440005', 'Complete portfolio review for 3 clients', 'Conduct quarterly portfolio reviews and provide recommendations', 120, 'weekly', NOW() + INTERVAL '3 days', 'high', 0, false, 'portfolio'),
('550e8400-e29b-41d4-a716-446655440006', 'Generate 2 new client referrals', 'Ask existing clients for referrals to expand your network', 200, 'weekly', NOW() + INTERVAL '5 days', 'medium', 0, false, 'referral'),
('550e8400-e29b-41d4-a716-446655440007', 'Update client risk profiles', 'Review and update risk assessment for 5 clients', 80, 'monthly', NOW() + INTERVAL '14 days', 'low', 0, false, 'compliance'),
('550e8400-e29b-41d4-a716-446655440008', 'Process 3 insurance proposals', 'Submit insurance proposals for clients needing coverage', 90, 'weekly', NOW() + INTERVAL '2 days', 'high', 0, false, 'insurance');

-- Insert sample badges
INSERT INTO gamification_badges (id, name, description, icon_url, xp_value, is_earned, earned_at, category) VALUES
('660e8400-e29b-41d4-a716-446655440001', 'Consistency King', 'Complete daily mission for 7 consecutive days', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 100, true, NOW() - INTERVAL '2 days', 'consistency'),
('660e8400-e29b-41d4-a716-446655440002', 'Growth Hacker', 'Achieve 10% AUM growth quarter', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 150, true, NOW() - INTERVAL '5 days', 'growth'),
('660e8400-e29b-41d4-a716-446655440003', 'Referral Star', 'Get 5 client referrals in a month', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 200, false, NULL, 'referral'),
('660e8400-e29b-41d4-a716-446655440004', 'Client Hero', 'Help 10 clients reach their financial goals', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 300, false, NULL, 'service'),
('660e8400-e29b-41d4-a716-446655440005', 'SIP Master', 'Successfully upsell SIPs worth ₹1L+ in a month', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 250, false, NULL, 'sales'),
('660e8400-e29b-41d4-a716-446655440006', 'Retention Champion', 'Maintain 95%+ client retention rate', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 180, false, NULL, 'retention'),
('660e8400-e29b-41d4-a716-446655440007', 'Portfolio Pro', 'Complete 20 portfolio reviews in a month', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 220, false, NULL, 'portfolio'),
('660e8400-e29b-41d4-a716-446655440008', 'Insurance Expert', 'Process 10 insurance proposals successfully', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 190, false, NULL, 'insurance'),
('660e8400-e29b-41d4-a716-446655440009', 'First Steps', 'Complete your first mission', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 50, true, NOW() - INTERVAL '10 days', 'beginner'),
('660e8400-e29b-41d4-a716-446655440010', 'Week Warrior', 'Complete 5 missions in a week', 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 120, false, NULL, 'consistency');

-- Insert sample opportunities
INSERT INTO opportunities (id, client_id, client_name, title, description, potential_value, priority, status, type, due_date, current_aum, last_touchpoint, last_contact_date) VALUES
('770e8400-e29b-41d4-a716-446655440001', 'c1', 'Ms. Anjali', 'Increase SIP — Ms. Anjali', 'Client expressed interest in increasing monthly SIP by ₹5,000', 8000.00, 'high', 'new', 'sip_increase', NOW() + INTERVAL '3 days', 250000.00, 'Phone call', NOW() - INTERVAL '2 days'),
('770e8400-e29b-41d4-a716-446655440002', 'c2', 'Mr. Ramesh', 'Portfolio Rebalancing — Mr. Ramesh', 'Portfolio needs rebalancing due to market changes', 15000.00, 'medium', 'contacted', 'portfolio_rebalance', NOW() + INTERVAL '5 days', 180000.00, 'Email', NOW() - INTERVAL '1 day'),
('770e8400-e29b-41d4-a716-446655440003', 'c3', 'Mr. Kumar', 'New Investment — Mr. Kumar', 'Client wants to invest ₹50,000 in new mutual funds', 50000.00, 'urgent', 'in_progress', 'new_investment', NOW() + INTERVAL '1 day', 320000.00, 'WhatsApp', NOW() - INTERVAL '6 hours'),
('770e8400-e29b-41d4-a716-446655440004', 'c4', 'Ms. Priya', 'Insurance Coverage — Ms. Priya', 'Client needs term insurance coverage worth ₹50L', 25000.00, 'high', 'new', 'insurance', NOW() + INTERVAL '7 days', 150000.00, 'Meeting', NOW() - INTERVAL '3 days'),
('770e8400-e29b-41d4-a716-446655440005', 'c5', 'Mr. Sharma', 'SIP Top-up — Mr. Sharma', 'Client can increase SIP by ₹3,000 per month', 6000.00, 'medium', 'contacted', 'sip_increase', NOW() + INTERVAL '4 days', 200000.00, 'Phone call', NOW() - INTERVAL '1 day'),
('770e8400-e29b-41d4-a716-446655440006', 'c6', 'Ms. Gupta', 'Portfolio Diversification — Ms. Gupta', 'Client wants to diversify into international funds', 30000.00, 'medium', 'new', 'new_investment', NOW() + INTERVAL '10 days', 400000.00, 'Email', NOW() - INTERVAL '2 days'),
('770e8400-e29b-41d4-a716-446655440007', 'c7', 'Mr. Patel', 'Emergency Fund Setup — Mr. Patel', 'Client needs to set up emergency fund of ₹2L', 2000.00, 'low', 'completed', 'new_investment', NOW() - INTERVAL '1 day', 100000.00, 'Phone call', NOW() - INTERVAL '1 day'),
('770e8400-e29b-41d4-a716-446655440008', 'c8', 'Ms. Singh', 'Retirement Planning — Ms. Singh', 'Client wants to start retirement planning with ₹10K monthly', 12000.00, 'high', 'in_progress', 'new_investment', NOW() + INTERVAL '2 days', 500000.00, 'Meeting', NOW() - INTERVAL '4 hours');

-- Insert sample mock tasks
INSERT INTO mock_tasks (id, title, description, client_name, type, xp_reward, is_completed, priority, due_date) VALUES
('880e8400-e29b-41d4-a716-446655440001', 'Follow up: SIP increase — Mr. Ramesh', 'Call and confirm increase by ₹2,000', 'Mr. Ramesh', 'sip_increase', 25, false, 'high', NOW() + INTERVAL '4 hours'),
('880e8400-e29b-41d4-a716-446655440002', 'Portfolio review — Ms. Anjali', 'Schedule quarterly review meeting', 'Ms. Anjali', 'portfolio_review', 30, false, 'medium', NOW() + INTERVAL '2 days'),
('880e8400-e29b-41d4-a716-446655440003', 'Insurance proposal — Mr. Kumar', 'Send term insurance proposal', 'Mr. Kumar', 'insurance', 40, false, 'high', NOW() + INTERVAL '1 day'),
('880e8400-e29b-41d4-a716-446655440004', 'Follow up: Portfolio rebalancing — Ms. Priya', 'Discuss rebalancing options', 'Ms. Priya', 'portfolio_review', 35, false, 'medium', NOW() + INTERVAL '3 days'),
('880e8400-e29b-41d4-a716-446655440005', 'Birthday wishes — Mr. Sharma', 'Send birthday greetings and portfolio update', 'Mr. Sharma', 'follow_up', 20, false, 'low', NOW() + INTERVAL '6 hours'),
('880e8400-e29b-41d4-a716-446655440006', 'New investment discussion — Ms. Gupta', 'Present international fund options', 'Ms. Gupta', 'new_investment', 45, false, 'high', NOW() + INTERVAL '1 day'),
('880e8400-e29b-41d4-a716-446655440007', 'Risk assessment update — Mr. Patel', 'Update risk profile based on recent changes', 'Mr. Patel', 'portfolio_review', 25, true, 'medium', NOW() - INTERVAL '2 hours'),
('880e8400-e29b-41d4-a716-446655440008', 'Retirement planning meeting — Ms. Singh', 'Conduct retirement planning session', 'Ms. Singh', 'new_investment', 50, false, 'urgent', NOW() + INTERVAL '8 hours');

-- Insert sample user XP (assuming user exists in auth.users)
-- Note: This will only work if there are actual users in the auth.users table
-- For demo purposes, we'll create a sample user XP entry
INSERT INTO user_xp (user_id, xp_points, level, last_updated) VALUES
('00000000-0000-0000-0000-000000000001', 2450, 'Silver', NOW())
ON CONFLICT (user_id) DO NOTHING;

-- Insert sample mission history
INSERT INTO mission_history (user_id, mission_id, completed_at, xp_earned) VALUES
('00000000-0000-0000-0000-000000000001', '550e8400-e29b-41d4-a716-446655440003', NOW() - INTERVAL '1 day', 75),
('00000000-0000-0000-0000-000000000001', '550e8400-e29b-41d4-a716-446655440007', NOW() - INTERVAL '3 days', 80),
('00000000-0000-0000-0000-000000000001', '550e8400-e29b-41d4-a716-446655440005', NOW() - INTERVAL '5 days', 120);

-- Insert sample badge history
INSERT INTO badge_history (user_id, badge_id, earned_at, xp_earned) VALUES
('00000000-0000-0000-0000-000000000001', '660e8400-e29b-41d4-a716-446655440001', NOW() - INTERVAL '2 days', 100),
('00000000-0000-0000-0000-000000000001', '660e8400-e29b-41d4-a716-446655440002', NOW() - INTERVAL '5 days', 150),
('00000000-0000-0000-0000-000000000001', '660e8400-e29b-41d4-a716-446655440009', NOW() - INTERVAL '10 days', 50);

-- Create a view for dashboard data
CREATE OR REPLACE VIEW dashboard_gamification_data AS
SELECT 
    -- Today's mission
    (SELECT json_build_object(
        'id', id,
        'title', title,
        'description', description,
        'xp_reward', xp_reward,
        'type', type,
        'due_date', due_date,
        'priority', priority,
        'progress', progress,
        'is_completed', is_completed,
        'category', category
    ) FROM gamification_missions 
    WHERE type = 'daily' AND due_date::date = CURRENT_DATE 
    ORDER BY priority DESC, created_at DESC 
    LIMIT 1) as todays_mission,
    
    -- Recent mock tasks
    (SELECT json_agg(json_build_object(
        'id', id,
        'title', title,
        'description', description,
        'client_name', client_name,
        'type', type,
        'xp_reward', xp_reward,
        'is_completed', is_completed,
        'priority', priority,
        'due_date', due_date
    )) FROM mock_tasks 
    WHERE is_completed = false 
    ORDER BY priority DESC, due_date ASC 
    LIMIT 5) as mock_tasks,
    
    -- Top opportunities
    (SELECT json_agg(json_build_object(
        'id', id,
        'client_name', client_name,
        'title', title,
        'description', description,
        'potential_value', potential_value,
        'priority', priority,
        'status', status,
        'type', type,
        'due_date', due_date,
        'current_aum', current_aum,
        'last_touchpoint', last_touchpoint,
        'last_contact_date', last_contact_date
    )) FROM opportunities 
    WHERE status IN ('new', 'contacted', 'in_progress')
    ORDER BY priority DESC, potential_value DESC 
    LIMIT 5) as opportunities,
    
    -- User XP info
    (SELECT json_build_object(
        'xp_points', xp_points,
        'level', level,
        'last_updated', last_updated
    ) FROM user_xp 
    WHERE user_id = '00000000-0000-0000-0000-000000000001') as user_xp,
    
    -- Recent badges
    (SELECT json_agg(json_build_object(
        'id', id,
        'name', name,
        'description', description,
        'icon_url', icon_url,
        'xp_value', xp_value,
        'is_earned', is_earned,
        'earned_at', earned_at,
        'category', category
    )) FROM gamification_badges 
    ORDER BY xp_value DESC 
    LIMIT 6) as badges;

-- Create a function to get dashboard data for a specific user
CREATE OR REPLACE FUNCTION get_dashboard_gamification_data(user_uuid UUID)
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_build_object(
        'todays_mission', (
            SELECT json_build_object(
                'id', id,
                'title', title,
                'description', description,
                'xp_reward', xp_reward,
                'type', type,
                'due_date', due_date,
                'priority', priority,
                'progress', progress,
                'is_completed', is_completed,
                'category', category
            ) FROM gamification_missions 
            WHERE type = 'daily' AND due_date::date = CURRENT_DATE 
            ORDER BY priority DESC, created_at DESC 
            LIMIT 1
        ),
        'mock_tasks', (
            SELECT json_agg(json_build_object(
                'id', id,
                'title', title,
                'description', description,
                'client_name', client_name,
                'type', type,
                'xp_reward', xp_reward,
                'is_completed', is_completed,
                'priority', priority,
                'due_date', due_date
            )) FROM mock_tasks 
            WHERE is_completed = false 
            ORDER BY priority DESC, due_date ASC 
            LIMIT 5
        ),
        'opportunities', (
            SELECT json_agg(json_build_object(
                'id', id,
                'client_name', client_name,
                'title', title,
                'description', description,
                'potential_value', potential_value,
                'priority', priority,
                'status', status,
                'type', type,
                'due_date', due_date,
                'current_aum', current_aum,
                'last_touchpoint', last_touchpoint,
                'last_contact_date', last_contact_date
            )) FROM opportunities 
            WHERE status IN ('new', 'contacted', 'in_progress')
            ORDER BY priority DESC, potential_value DESC 
            LIMIT 5
        ),
        'user_xp', (
            SELECT json_build_object(
                'xp_points', xp_points,
                'level', level,
                'last_updated', last_updated
            ) FROM user_xp 
            WHERE user_id = user_uuid
        ),
        'badges', (
            SELECT json_agg(json_build_object(
                'id', id,
                'name', name,
                'description', description,
                'icon_url', icon_url,
                'xp_value', xp_value,
                'is_earned', is_earned,
                'earned_at', earned_at,
                'category', category
            )) FROM gamification_badges 
            ORDER BY xp_value DESC 
            LIMIT 6
        )
    ) INTO result;
    
    RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT ON gamification_missions TO authenticated;
GRANT SELECT ON gamification_badges TO authenticated;
GRANT SELECT ON opportunities TO authenticated;
GRANT SELECT ON mock_tasks TO authenticated;
GRANT SELECT ON mission_history TO authenticated;
GRANT SELECT ON badge_history TO authenticated;
GRANT SELECT, UPDATE, INSERT ON user_xp TO authenticated;
GRANT EXECUTE ON FUNCTION award_xp(UUID, INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION complete_mission(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION earn_badge(UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION get_user_level_info(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION get_dashboard_gamification_data(UUID) TO authenticated;
































