-- Remove RLS policies
DROP POLICY IF EXISTS "Users can view own clients" ON clients;
DROP POLICY IF EXISTS "Users can insert own clients" ON clients;
DROP POLICY IF EXISTS "Users can update own clients" ON clients;
DROP POLICY IF EXISTS "Users can delete own clients" ON clients;

-- Remove column and index
DROP INDEX IF EXISTS idx_clients_assigned_mfd_user_id;
ALTER TABLE clients DROP COLUMN IF EXISTS assigned_mfd_user_id;













