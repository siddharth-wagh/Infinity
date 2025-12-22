-- Fix Fund Bank schema issues
-- 1. Increase scheme_code length to accommodate longer codes (some AMFI codes are > 20 chars)
-- 2. Update all related tables that reference scheme_code

-- Increase scheme_code column size in fund_master
ALTER TABLE fund_master 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

-- Update nav_history scheme_code to match (foreign key will be updated automatically)
ALTER TABLE nav_history 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

-- Update all other tables that reference scheme_code
ALTER TABLE fund_performance 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE fund_metrics 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE portfolio_holdings 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE asset_allocation 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE sector_allocation 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE fund_risk_profile 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE scheme_managers 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE scheme_benchmarks 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE fund_alerts 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE fund_watchlist 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

ALTER TABLE client_fund_holdings 
  ALTER COLUMN scheme_code TYPE VARCHAR(50);

-- Note: Foreign key constraints will automatically update to match the new size

