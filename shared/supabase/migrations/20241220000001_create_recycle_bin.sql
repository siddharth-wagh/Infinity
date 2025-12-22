-- Create recycle bin table
CREATE TABLE IF NOT EXISTS recycle_bin (
    id BIGSERIAL PRIMARY KEY,
    item_id TEXT NOT NULL,
    item_type TEXT NOT NULL, -- 'client', 'goal', 'task', 'touchpoint', 'nca', 'ebu'
    item_name TEXT NOT NULL,
    item_data JSONB NOT NULL,
    client_id TEXT,
    deleted_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    auto_delete_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes for better performance
CREATE INDEX IF NOT EXISTS idx_recycle_bin_item_type ON recycle_bin(item_type);
CREATE INDEX IF NOT EXISTS idx_recycle_bin_deleted_at ON recycle_bin(deleted_at);
CREATE INDEX IF NOT EXISTS idx_recycle_bin_auto_delete ON recycle_bin(auto_delete_at);
CREATE INDEX IF NOT EXISTS idx_recycle_bin_client_id ON recycle_bin(client_id);

-- Function to auto-cleanup old items (runs every 45 days)
CREATE OR REPLACE FUNCTION auto_cleanup_recycle_bin()
RETURNS void AS $$
BEGIN
    -- Delete items older than 45 days
    DELETE FROM recycle_bin 
    WHERE deleted_at < NOW() - INTERVAL '45 days';
    
    -- Log the cleanup
    RAISE NOTICE 'Recycle bin auto-cleanup completed: Removed items older than 45 days';
END;
$$ LANGUAGE plpgsql;

-- Create a scheduled job to run auto-cleanup every 45 days
-- Note: This requires pg_cron extension to be enabled in Supabase
-- SELECT cron.schedule('recycle-bin-cleanup', '0 2 */45 * *', 'SELECT auto_cleanup_recycle_bin();');

-- RLS policies for recycle bin
ALTER TABLE recycle_bin ENABLE ROW LEVEL SECURITY;

-- Policy: Users can only see their own deleted items
CREATE POLICY "Users can view own recycle bin items" ON recycle_bin
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = recycle_bin.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
        OR client_id IS NULL -- Allow viewing items without client association
    );

-- Policy: Users can insert their own items
CREATE POLICY "Users can insert own recycle bin items" ON recycle_bin
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = recycle_bin.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
        OR client_id IS NULL
    );

-- Policy: Users can update their own items
CREATE POLICY "Users can update own recycle bin items" ON recycle_bin
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = recycle_bin.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
        OR client_id IS NULL
    );

-- Policy: Users can delete their own items
CREATE POLICY "Users can delete own recycle bin items" ON recycle_bin
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM clients 
            WHERE clients.id = recycle_bin.client_id 
            AND clients.assigned_mfd_user_id = auth.uid()
        )
        OR client_id IS NULL
    );


