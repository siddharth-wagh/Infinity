-- Remove all RLS policies
DROP POLICY IF EXISTS "Users can view own goals" ON goals;
DROP POLICY IF EXISTS "Users can insert own goals" ON goals;
DROP POLICY IF EXISTS "Users can update own goals" ON goals;
DROP POLICY IF EXISTS "Users can delete own goals" ON goals;

DROP POLICY IF EXISTS "Users can view own tasks" ON tasks;
DROP POLICY IF EXISTS "Users can insert own tasks" ON tasks;
DROP POLICY IF EXISTS "Users can update own tasks" ON tasks;
DROP POLICY IF EXISTS "Users can delete own tasks" ON tasks;

DROP POLICY IF EXISTS "Users can view own used_tools" ON used_tools;
DROP POLICY IF EXISTS "Users can insert own used_tools" ON used_tools;
DROP POLICY IF EXISTS "Users can update own used_tools" ON used_tools;
DROP POLICY IF EXISTS "Users can delete own used_tools" ON used_tools;













