-- Add INSERT and UPDATE policies for Fund Bank tables
-- This allows authenticated users to sync AMFI data

-- Drop existing policies if they exist (to allow re-running this migration)
DROP POLICY IF EXISTS "Allow authenticated insert on fund_master" ON fund_master;
DROP POLICY IF EXISTS "Allow authenticated update on fund_master" ON fund_master;

-- Fund Master - Allow authenticated users to insert and update
CREATE POLICY "Allow authenticated insert on fund_master" ON fund_master
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on fund_master" ON fund_master
    FOR UPDATE USING (auth.role() = 'authenticated');

-- NAV History - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on nav_history" ON nav_history;
DROP POLICY IF EXISTS "Allow authenticated update on nav_history" ON nav_history;

CREATE POLICY "Allow authenticated insert on nav_history" ON nav_history
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on nav_history" ON nav_history
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Fund Performance - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on fund_performance" ON fund_performance;
DROP POLICY IF EXISTS "Allow authenticated update on fund_performance" ON fund_performance;

CREATE POLICY "Allow authenticated insert on fund_performance" ON fund_performance
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on fund_performance" ON fund_performance
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Fund Metrics - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on fund_metrics" ON fund_metrics;
DROP POLICY IF EXISTS "Allow authenticated update on fund_metrics" ON fund_metrics;

CREATE POLICY "Allow authenticated insert on fund_metrics" ON fund_metrics
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on fund_metrics" ON fund_metrics
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Portfolio Holdings - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on portfolio_holdings" ON portfolio_holdings;
DROP POLICY IF EXISTS "Allow authenticated update on portfolio_holdings" ON portfolio_holdings;

CREATE POLICY "Allow authenticated insert on portfolio_holdings" ON portfolio_holdings
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on portfolio_holdings" ON portfolio_holdings
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Asset Allocation - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on asset_allocation" ON asset_allocation;
DROP POLICY IF EXISTS "Allow authenticated update on asset_allocation" ON asset_allocation;

CREATE POLICY "Allow authenticated insert on asset_allocation" ON asset_allocation
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on asset_allocation" ON asset_allocation
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Sector Allocation - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on sector_allocation" ON sector_allocation;
DROP POLICY IF EXISTS "Allow authenticated update on sector_allocation" ON sector_allocation;

CREATE POLICY "Allow authenticated insert on sector_allocation" ON sector_allocation
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on sector_allocation" ON sector_allocation
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Fund Risk Profile - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on fund_risk_profile" ON fund_risk_profile;
DROP POLICY IF EXISTS "Allow authenticated update on fund_risk_profile" ON fund_risk_profile;

CREATE POLICY "Allow authenticated insert on fund_risk_profile" ON fund_risk_profile
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on fund_risk_profile" ON fund_risk_profile
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Fund Alerts - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on fund_alerts" ON fund_alerts;
DROP POLICY IF EXISTS "Allow authenticated update on fund_alerts" ON fund_alerts;

CREATE POLICY "Allow authenticated insert on fund_alerts" ON fund_alerts
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on fund_alerts" ON fund_alerts
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Fund Managers - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on fund_managers" ON fund_managers;
DROP POLICY IF EXISTS "Allow authenticated update on fund_managers" ON fund_managers;

CREATE POLICY "Allow authenticated insert on fund_managers" ON fund_managers
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on fund_managers" ON fund_managers
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Scheme Managers - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on scheme_managers" ON scheme_managers;
DROP POLICY IF EXISTS "Allow authenticated update on scheme_managers" ON scheme_managers;

CREATE POLICY "Allow authenticated insert on scheme_managers" ON scheme_managers
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on scheme_managers" ON scheme_managers
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Benchmarks - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on benchmarks" ON benchmarks;
DROP POLICY IF EXISTS "Allow authenticated update on benchmarks" ON benchmarks;

CREATE POLICY "Allow authenticated insert on benchmarks" ON benchmarks
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on benchmarks" ON benchmarks
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Scheme Benchmarks - Allow authenticated users to insert and update
DROP POLICY IF EXISTS "Allow authenticated insert on scheme_benchmarks" ON scheme_benchmarks;
DROP POLICY IF EXISTS "Allow authenticated update on scheme_benchmarks" ON scheme_benchmarks;

CREATE POLICY "Allow authenticated insert on scheme_benchmarks" ON scheme_benchmarks
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on scheme_benchmarks" ON scheme_benchmarks
    FOR UPDATE USING (auth.role() = 'authenticated');

