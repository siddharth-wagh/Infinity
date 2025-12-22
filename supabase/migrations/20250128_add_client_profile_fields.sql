-- Add new Client Profile fields for Source Profile, Product Profile, and Servicing
-- Source Profile fields
ALTER TABLE clients 
ADD COLUMN IF NOT EXISTS client_creation_year int,
ADD COLUMN IF NOT EXISTS source_description text;

-- Product Profile fields
ALTER TABLE clients 
ADD COLUMN IF NOT EXISTS term numeric,
ADD COLUMN IF NOT EXISTS health numeric,
ADD COLUMN IF NOT EXISTS pa numeric,
ADD COLUMN IF NOT EXISTS swp_corpus numeric,
ADD COLUMN IF NOT EXISTS pms_aif numeric,
ADD COLUMN IF NOT EXISTS las numeric,
ADD COLUMN IF NOT EXISTS li_premium numeric,
ADD COLUMN IF NOT EXISTS ulips numeric;

-- Add comments for documentation
COMMENT ON COLUMN clients.client_creation_year IS 'Year when client was created';
COMMENT ON COLUMN clients.source_description IS 'Description of the source';
COMMENT ON COLUMN clients.term IS 'Term insurance amount';
COMMENT ON COLUMN clients.health IS 'Health insurance amount';
COMMENT ON COLUMN clients.pa IS 'Personal Accident insurance amount';
COMMENT ON COLUMN clients.swp_corpus IS 'SWP (Systematic Withdrawal Plan) Corpus amount';
COMMENT ON COLUMN clients.pms_aif IS 'PMS AIF (Portfolio Management Services Alternative Investment Fund) amount';
COMMENT ON COLUMN clients.las IS 'LAS (Loan Against Securities) amount';
COMMENT ON COLUMN clients.li_premium IS 'Life Insurance Premium (Savings Plan) amount';
COMMENT ON COLUMN clients.ulips IS 'ULIPs (Unit Linked Insurance Plans) amount';









