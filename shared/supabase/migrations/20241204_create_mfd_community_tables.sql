-- ============================================================================
-- MFD COMMUNITY - Social Forum for Mutual Fund Distributors
-- ============================================================================

-- ============================================================================
-- 1. COMMUNITY CATEGORIES (Topics/Channels)
-- ============================================================================
CREATE TABLE IF NOT EXISTS community_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    icon TEXT DEFAULT 'forum',  -- Material icon name
    color TEXT DEFAULT '#FF6B35',  -- Hex color
    sort_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert default categories
INSERT INTO community_categories (name, slug, description, icon, color, sort_order) VALUES
    ('General Discussion', 'general', 'Open discussions about anything MFD-related', 'chat', '#4CAF50', 1),
    ('Market Insights', 'market-insights', 'Share market analysis, trends, and predictions', 'trending_up', '#2196F3', 2),
    ('Product Knowledge', 'product-knowledge', 'Discuss mutual funds, insurance, and financial products', 'school', '#9C27B0', 3),
    ('Client Management', 'client-management', 'Tips and strategies for managing clients', 'people', '#FF9800', 4),
    ('Compliance & Regulations', 'compliance', 'SEBI regulations, compliance updates, and best practices', 'gavel', '#F44336', 5),
    ('Technology & Tools', 'tech-tools', 'Apps, software, and tools for MFDs', 'devices', '#00BCD4', 6),
    ('Success Stories', 'success-stories', 'Share your wins and celebrate achievements', 'emoji_events', '#FFC107', 7),
    ('Help & Support', 'help-support', 'Ask questions and get help from the community', 'help', '#795548', 8),
    ('Off-Topic', 'off-topic', 'Non-work discussions and casual chat', 'weekend', '#607D8B', 9)
ON CONFLICT (slug) DO NOTHING;

-- ============================================================================
-- 2. COMMUNITY POSTS (Main threads/discussions)
-- ============================================================================
CREATE TABLE IF NOT EXISTS community_posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    category_id UUID REFERENCES community_categories(id) ON DELETE SET NULL,
    
    -- Content
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    content_html TEXT,  -- For rich text rendering
    
    -- Media attachments (JSON array of URLs)
    attachments JSONB DEFAULT '[]'::jsonb,
    
    -- Metadata
    is_pinned BOOLEAN DEFAULT false,
    is_locked BOOLEAN DEFAULT false,  -- No more comments allowed
    is_anonymous BOOLEAN DEFAULT false,  -- Hide author name
    
    -- Counters (denormalized for performance)
    view_count INTEGER DEFAULT 0,
    like_count INTEGER DEFAULT 0,
    comment_count INTEGER DEFAULT 0,
    
    -- Tags for searchability
    tags TEXT[] DEFAULT '{}',
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    last_activity_at TIMESTAMPTZ DEFAULT NOW()  -- Updated when new comment
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_community_posts_author ON community_posts(author_id);
CREATE INDEX IF NOT EXISTS idx_community_posts_category ON community_posts(category_id);
CREATE INDEX IF NOT EXISTS idx_community_posts_created ON community_posts(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_community_posts_activity ON community_posts(last_activity_at DESC);
CREATE INDEX IF NOT EXISTS idx_community_posts_tags ON community_posts USING gin(tags);

-- Full text search
CREATE INDEX IF NOT EXISTS idx_community_posts_search ON community_posts 
    USING gin(to_tsvector('english', title || ' ' || content));

-- ============================================================================
-- 3. COMMUNITY COMMENTS (Replies to posts)
-- ============================================================================
CREATE TABLE IF NOT EXISTS community_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES community_posts(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    parent_id UUID REFERENCES community_comments(id) ON DELETE CASCADE,  -- For nested replies
    
    -- Content
    content TEXT NOT NULL,
    content_html TEXT,
    
    -- Metadata
    is_anonymous BOOLEAN DEFAULT false,
    like_count INTEGER DEFAULT 0,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_community_comments_post ON community_comments(post_id);
CREATE INDEX IF NOT EXISTS idx_community_comments_author ON community_comments(author_id);
CREATE INDEX IF NOT EXISTS idx_community_comments_parent ON community_comments(parent_id);
CREATE INDEX IF NOT EXISTS idx_community_comments_created ON community_comments(created_at DESC);

-- ============================================================================
-- 4. COMMUNITY REACTIONS (Likes, etc.)
-- ============================================================================
CREATE TABLE IF NOT EXISTS community_reactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    post_id UUID REFERENCES community_posts(id) ON DELETE CASCADE,
    comment_id UUID REFERENCES community_comments(id) ON DELETE CASCADE,
    reaction_type TEXT DEFAULT 'like',  -- 'like', 'helpful', 'insightful', 'celebrate'
    created_at TIMESTAMPTZ DEFAULT NOW(),
    
    -- Ensure user can only react once per post/comment
    CONSTRAINT unique_post_reaction UNIQUE (user_id, post_id),
    CONSTRAINT unique_comment_reaction UNIQUE (user_id, comment_id),
    CONSTRAINT reaction_target CHECK (
        (post_id IS NOT NULL AND comment_id IS NULL) OR
        (post_id IS NULL AND comment_id IS NOT NULL)
    )
);

CREATE INDEX IF NOT EXISTS idx_community_reactions_user ON community_reactions(user_id);
CREATE INDEX IF NOT EXISTS idx_community_reactions_post ON community_reactions(post_id);
CREATE INDEX IF NOT EXISTS idx_community_reactions_comment ON community_reactions(comment_id);

-- ============================================================================
-- 5. COMMUNITY BOOKMARKS (Save posts for later)
-- ============================================================================
CREATE TABLE IF NOT EXISTS community_bookmarks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    post_id UUID NOT NULL REFERENCES community_posts(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    
    CONSTRAINT unique_bookmark UNIQUE (user_id, post_id)
);

CREATE INDEX IF NOT EXISTS idx_community_bookmarks_user ON community_bookmarks(user_id);

-- ============================================================================
-- 6. COMMUNITY USER PROFILES (Extended profile for community)
-- ============================================================================
CREATE TABLE IF NOT EXISTS community_profiles (
    user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    display_name TEXT,
    bio TEXT,
    avatar_url TEXT,
    location TEXT,
    experience_years INTEGER,
    specializations TEXT[] DEFAULT '{}',  -- e.g., ['Equity', 'Debt', 'Insurance']
    
    -- Stats (denormalized)
    post_count INTEGER DEFAULT 0,
    comment_count INTEGER DEFAULT 0,
    reputation_score INTEGER DEFAULT 0,  -- Based on likes received
    
    -- Badges/achievements
    badges JSONB DEFAULT '[]'::jsonb,
    
    -- Settings
    email_notifications BOOLEAN DEFAULT true,
    is_verified BOOLEAN DEFAULT false,  -- Verified MFD
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- 7. COMMUNITY NOTIFICATIONS
-- ============================================================================
CREATE TABLE IF NOT EXISTS community_notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    type TEXT NOT NULL,  -- 'comment', 'reply', 'like', 'mention', 'follow'
    title TEXT NOT NULL,
    body TEXT,
    
    -- Related entities
    post_id UUID REFERENCES community_posts(id) ON DELETE CASCADE,
    comment_id UUID REFERENCES community_comments(id) ON DELETE CASCADE,
    actor_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_community_notifications_user ON community_notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_community_notifications_unread ON community_notifications(user_id) WHERE is_read = false;

-- ============================================================================
-- ROW LEVEL SECURITY
-- ============================================================================

-- Posts: Everyone can read, authors can edit/delete their own
ALTER TABLE community_posts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view posts" ON community_posts
    FOR SELECT USING (true);

CREATE POLICY "Authenticated users can create posts" ON community_posts
    FOR INSERT WITH CHECK (auth.uid() = author_id);

CREATE POLICY "Authors can update their posts" ON community_posts
    FOR UPDATE USING (auth.uid() = author_id);

CREATE POLICY "Authors can delete their posts" ON community_posts
    FOR DELETE USING (auth.uid() = author_id);

-- Comments
ALTER TABLE community_comments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view comments" ON community_comments
    FOR SELECT USING (true);

CREATE POLICY "Authenticated users can create comments" ON community_comments
    FOR INSERT WITH CHECK (auth.uid() = author_id);

CREATE POLICY "Authors can update their comments" ON community_comments
    FOR UPDATE USING (auth.uid() = author_id);

CREATE POLICY "Authors can delete their comments" ON community_comments
    FOR DELETE USING (auth.uid() = author_id);

-- Reactions
ALTER TABLE community_reactions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view reactions" ON community_reactions
    FOR SELECT USING (true);

CREATE POLICY "Users can manage their reactions" ON community_reactions
    FOR ALL USING (auth.uid() = user_id);

-- Bookmarks
ALTER TABLE community_bookmarks ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage their bookmarks" ON community_bookmarks
    FOR ALL USING (auth.uid() = user_id);

-- Profiles: Anyone can view, users can edit their own
ALTER TABLE community_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view profiles" ON community_profiles
    FOR SELECT USING (true);

CREATE POLICY "Users can manage their profile" ON community_profiles
    FOR ALL USING (auth.uid() = user_id);

-- Notifications
ALTER TABLE community_notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their notifications" ON community_notifications
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update their notifications" ON community_notifications
    FOR UPDATE USING (auth.uid() = user_id);

-- Categories: Anyone can read
ALTER TABLE community_categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view categories" ON community_categories
    FOR SELECT USING (true);

-- ============================================================================
-- TRIGGERS & FUNCTIONS
-- ============================================================================

-- Update post comment count
CREATE OR REPLACE FUNCTION update_post_comment_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE community_posts 
        SET comment_count = comment_count + 1,
            last_activity_at = NOW()
        WHERE id = NEW.post_id;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE community_posts 
        SET comment_count = GREATEST(0, comment_count - 1)
        WHERE id = OLD.post_id;
    END IF;
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trigger_update_post_comment_count
    AFTER INSERT OR DELETE ON community_comments
    FOR EACH ROW
    EXECUTE FUNCTION update_post_comment_count();

-- Update like counts
CREATE OR REPLACE FUNCTION update_reaction_counts()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.post_id IS NOT NULL THEN
            UPDATE community_posts SET like_count = like_count + 1 WHERE id = NEW.post_id;
        ELSIF NEW.comment_id IS NOT NULL THEN
            UPDATE community_comments SET like_count = like_count + 1 WHERE id = NEW.comment_id;
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        IF OLD.post_id IS NOT NULL THEN
            UPDATE community_posts SET like_count = GREATEST(0, like_count - 1) WHERE id = OLD.post_id;
        ELSIF OLD.comment_id IS NOT NULL THEN
            UPDATE community_comments SET like_count = GREATEST(0, like_count - 1) WHERE id = OLD.comment_id;
        END IF;
    END IF;
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trigger_update_reaction_counts
    AFTER INSERT OR DELETE ON community_reactions
    FOR EACH ROW
    EXECUTE FUNCTION update_reaction_counts();

-- Auto-create community profile on first post/comment
CREATE OR REPLACE FUNCTION ensure_community_profile()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO community_profiles (user_id)
    VALUES (NEW.author_id)
    ON CONFLICT (user_id) DO NOTHING;
    
    -- Update post/comment count
    IF TG_TABLE_NAME = 'community_posts' THEN
        UPDATE community_profiles SET post_count = post_count + 1 WHERE user_id = NEW.author_id;
    ELSIF TG_TABLE_NAME = 'community_comments' THEN
        UPDATE community_profiles SET comment_count = comment_count + 1 WHERE user_id = NEW.author_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trigger_ensure_profile_on_post
    AFTER INSERT ON community_posts
    FOR EACH ROW
    EXECUTE FUNCTION ensure_community_profile();

CREATE TRIGGER trigger_ensure_profile_on_comment
    AFTER INSERT ON community_comments
    FOR EACH ROW
    EXECUTE FUNCTION ensure_community_profile();

-- Updated at trigger
CREATE OR REPLACE FUNCTION update_community_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_posts_updated_at
    BEFORE UPDATE ON community_posts
    FOR EACH ROW
    EXECUTE FUNCTION update_community_updated_at();

CREATE TRIGGER trigger_comments_updated_at
    BEFORE UPDATE ON community_comments
    FOR EACH ROW
    EXECUTE FUNCTION update_community_updated_at();

CREATE TRIGGER trigger_profiles_updated_at
    BEFORE UPDATE ON community_profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_community_updated_at();

-- ============================================================================
-- COMMENTS
-- ============================================================================
COMMENT ON TABLE community_posts IS 'Main discussion threads in the MFD Community forum';
COMMENT ON TABLE community_comments IS 'Replies and comments on community posts';
COMMENT ON TABLE community_reactions IS 'Likes and reactions on posts and comments';
COMMENT ON TABLE community_categories IS 'Topic categories for organizing discussions';
COMMENT ON TABLE community_profiles IS 'Extended user profiles for community features';











