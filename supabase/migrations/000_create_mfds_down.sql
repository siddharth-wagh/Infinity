-- Drop mfds table and related objects
DROP TRIGGER IF EXISTS update_mfds_updated_at ON mfds;
DROP FUNCTION IF EXISTS update_updated_at_column();
DROP TABLE IF EXISTS mfds CASCADE;













