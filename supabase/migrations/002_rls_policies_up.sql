-- Enable RLS on all related tables and create policies

-- Goals table
ALTER TABLE goals ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Users can view own goals" ON goals;
DROP POLICY IF EXISTS "Users can insert own goals" ON goals;
DROP POLICY IF EXISTS "Users can update own goals" ON goals;
DROP POLICY IF EXISTS "Users can delete own goals" ON goals;

CREATE POLICY "Users can view own goals" ON goals
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = goals.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert own goals" ON goals
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = goals.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can update own goals" ON goals
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = goals.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    ) WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = goals.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete own goals" ON goals
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = goals.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

-- Tasks table
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Users can view own tasks" ON tasks;
DROP POLICY IF EXISTS "Users can insert own tasks" ON tasks;
DROP POLICY IF EXISTS "Users can update own tasks" ON tasks;
DROP POLICY IF EXISTS "Users can delete own tasks" ON tasks;

CREATE POLICY "Users can view own tasks" ON tasks
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = tasks.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert own tasks" ON tasks
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = tasks.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can update own tasks" ON tasks
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = tasks.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    ) WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = tasks.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete own tasks" ON tasks
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = tasks.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

-- Used tools table
ALTER TABLE used_tools ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Users can view own used_tools" ON used_tools;
DROP POLICY IF EXISTS "Users can insert own used_tools" ON used_tools;
DROP POLICY IF EXISTS "Users can update own used_tools" ON used_tools;
DROP POLICY IF EXISTS "Users can delete own used_tools" ON used_tools;

CREATE POLICY "Users can view own used_tools" ON used_tools
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = used_tools.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert own used_tools" ON used_tools
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = used_tools.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can update own used_tools" ON used_tools
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = used_tools.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    ) WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = used_tools.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "Users can delete own used_tools" ON used_tools
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = used_tools.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
    );













