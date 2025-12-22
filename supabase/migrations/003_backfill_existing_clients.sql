-- Backfill script to assign existing clients to Leonardo D'Souza
-- REPLACE <LEONARDO_USER_ID> with the actual Supabase user ID for Leonardo D'Souza
-- To find Leonardo's user ID, run: SELECT id FROM auth.users WHERE email = 'dsouzaleonardo0705@gmail.com';

-- Update all existing clients to be assigned to Leonardo
UPDATE clients 
SET assigned_mfd_user_id = '<LEONARDO_USER_ID>'
WHERE assigned_mfd_user_id IS NULL;

-- Create Leonardo's MFD profile if it doesn't exist
INSERT INTO mfds (user_id, name, email, phone, address)
SELECT 
    '<LEONARDO_USER_ID>',
    'Leonardo D''Souza',
    'dsouzaleonardo0705@gmail.com',
    '+919876543210',
    'Mumbai, Maharashtra, India'
WHERE NOT EXISTS (
    SELECT 1 FROM mfds WHERE user_id = '<LEONARDO_USER_ID>'
);

-- Verify the backfill
SELECT 
    COUNT(*) as total_clients,
    COUNT(assigned_mfd_user_id) as clients_with_mfd,
    COUNT(CASE WHEN assigned_mfd_user_id = '<LEONARDO_USER_ID>' THEN 1 END) as leonardo_clients
FROM clients;













