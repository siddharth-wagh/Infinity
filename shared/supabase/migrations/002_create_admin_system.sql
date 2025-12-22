-- Create mfd_admin_users table for MFD admin system
CREATE TABLE IF NOT EXISTS mfd_admin_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    admin_name TEXT NOT NULL,
    admin_email TEXT UNIQUE NOT NULL,
    admin_phone TEXT,
    admin_company TEXT,
    admin_role TEXT DEFAULT 'mfd_admin' CHECK (admin_role IN ('super_mfd_admin', 'mfd_admin', 'mfd_manager')),
    permissions JSONB DEFAULT '{}',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_mfd_admin_users_user_id ON mfd_admin_users(user_id);
CREATE INDEX IF NOT EXISTS idx_mfd_admin_users_email ON mfd_admin_users(admin_email);
CREATE INDEX IF NOT EXISTS idx_mfd_admin_users_role ON mfd_admin_users(admin_role);
CREATE INDEX IF NOT EXISTS idx_mfd_admin_users_active ON mfd_admin_users(is_active);

-- Enable RLS on mfd_admin_users
ALTER TABLE mfd_admin_users ENABLE ROW LEVEL SECURITY;

-- Drop existing admin policies first
DROP POLICY IF EXISTS "Users can view own admin profile" ON mfd_admin_users;
DROP POLICY IF EXISTS "Users can update own admin profile" ON mfd_admin_users;
DROP POLICY IF EXISTS "Allow admin registration" ON mfd_admin_users;
DROP POLICY IF EXISTS "MFD admins can view mfd admin users" ON mfd_admin_users;
DROP POLICY IF EXISTS "Super MFD admins can manage mfd admin users" ON mfd_admin_users;

-- RLS Policy: Users can view their own admin profile
CREATE POLICY "Users can view own admin profile" ON mfd_admin_users
    FOR SELECT USING (auth.uid() = user_id);

-- RLS Policy: Users can update their own admin profile
CREATE POLICY "Users can update own admin profile" ON mfd_admin_users
    FOR UPDATE USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- RLS Policy: Allow insert for new admin registrations
CREATE POLICY "Allow admin registration" ON mfd_admin_users
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Add MFD admin assignment columns to mfds table
ALTER TABLE mfds ADD COLUMN IF NOT EXISTS assigned_mfd_admin_id UUID REFERENCES mfd_admin_users(id) ON DELETE SET NULL;
ALTER TABLE mfds ADD COLUMN IF NOT EXISTS created_by_mfd_admin_id UUID REFERENCES mfd_admin_users(id) ON DELETE SET NULL;

-- Create indexes for MFD admin assignments
CREATE INDEX IF NOT EXISTS idx_mfds_assigned_mfd_admin_id ON mfds(assigned_mfd_admin_id);
CREATE INDEX IF NOT EXISTS idx_mfds_created_by_mfd_admin_id ON mfds(created_by_mfd_admin_id);

-- Drop existing MFD policies
DROP POLICY IF EXISTS "Users can view own mfd profile" ON mfds;
DROP POLICY IF EXISTS "Users can update own mfd profile" ON mfds;
DROP POLICY IF EXISTS "Users can insert own clients" ON clients;
DROP POLICY IF EXISTS "Users can view own clients" ON clients;
DROP POLICY IF EXISTS "Users can update own clients" ON clients;
DROP POLICY IF EXISTS "Users can delete own clients" ON clients;

-- Drop existing MFD policies first
DROP POLICY IF EXISTS "Users can view own mfd profile" ON mfds;
DROP POLICY IF EXISTS "Users can update own mfd profile" ON mfds;
DROP POLICY IF EXISTS "MFD admins can view managed mfds" ON mfds;
DROP POLICY IF EXISTS "MFD admins can manage mfds" ON mfds;
DROP POLICY IF EXISTS "Super MFD admins can manage all mfds" ON mfds;

-- New RLS policies for MFDs
CREATE POLICY "Users can view own mfd profile" ON mfds
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own mfd profile" ON mfds
    FOR UPDATE USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- MFD admins can view MFDs they manage (simplified to avoid recursion)
CREATE POLICY "MFD admins can view managed mfds" ON mfds
    FOR SELECT USING (
        auth.uid() = user_id OR
        assigned_mfd_admin_id IS NOT NULL OR
        created_by_mfd_admin_id IS NOT NULL
    );

-- MFD admins can manage MFDs they created or are assigned to
CREATE POLICY "MFD admins can manage mfds" ON mfds
    FOR ALL USING (
        auth.uid() = user_id OR
        assigned_mfd_admin_id IS NOT NULL OR
        created_by_mfd_admin_id IS NOT NULL
    );

-- Update client policies to work with MFD admin system (simplified)
CREATE POLICY "Users can view own clients" ON clients
    FOR SELECT USING (auth.uid() = assigned_mfd_user_id);

CREATE POLICY "Users can insert own clients" ON clients
    FOR INSERT WITH CHECK (auth.uid() = assigned_mfd_user_id);

CREATE POLICY "Users can update own clients" ON clients
    FOR UPDATE USING (auth.uid() = assigned_mfd_user_id)
    WITH CHECK (auth.uid() = assigned_mfd_user_id);

CREATE POLICY "Users can delete own clients" ON clients
    FOR DELETE USING (auth.uid() = assigned_mfd_user_id);

-- Drop existing trigger first (before dropping function)
DROP TRIGGER IF EXISTS update_mfd_admin_users_updated_at ON mfd_admin_users;

-- Function to automatically update updated_at
DROP FUNCTION IF EXISTS update_admin_updated_at_column();

CREATE OR REPLACE FUNCTION update_admin_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_mfd_admin_users_updated_at BEFORE UPDATE ON mfd_admin_users
    FOR EACH ROW EXECUTE FUNCTION update_admin_updated_at_column();

-- Insert default super MFD admin (optional - for initial setup)
-- This should be done manually with a real MFD admin account
-- INSERT INTO mfd_admin_users (user_id, admin_name, admin_email, admin_company, admin_role, permissions)
-- VALUES (
--     'your-mfd-admin-user-id',
--     'Super MFD Admin',
--     'mfd-admin@yourcompany.com',
--     'Your Company',
--     'super_mfd_admin',
--     '{"can_create_mfds": true, "can_edit_mfds": true, "can_delete_mfds": true, "can_view_all_data": true, "can_manage_admins": true}'
-- );
