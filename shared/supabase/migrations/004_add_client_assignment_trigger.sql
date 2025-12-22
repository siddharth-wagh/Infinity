-- Create trigger to automatically assign clients to the current authenticated user
-- This fixes the RLS policy issue where assigned_mfd_user_id was not being set

-- Function to automatically set assigned_mfd_user_id to current user
CREATE OR REPLACE FUNCTION set_client_assigned_mfd_user()
RETURNS TRIGGER AS $$
BEGIN
    -- Only set if not already set (allows manual override if needed)
    IF NEW.assigned_mfd_user_id IS NULL THEN
        NEW.assigned_mfd_user_id = auth.uid();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger on clients table
DROP TRIGGER IF EXISTS set_client_assigned_mfd_user_trigger ON clients;
CREATE TRIGGER set_client_assigned_mfd_user_trigger
    BEFORE INSERT ON clients
    FOR EACH ROW
    EXECUTE FUNCTION set_client_assigned_mfd_user();

-- Also create trigger for UPDATE to handle cases where assigned_mfd_user_id might be cleared
CREATE TRIGGER set_client_assigned_mfd_user_update_trigger
    BEFORE UPDATE ON clients
    FOR EACH ROW
    EXECUTE FUNCTION set_client_assigned_mfd_user();








































