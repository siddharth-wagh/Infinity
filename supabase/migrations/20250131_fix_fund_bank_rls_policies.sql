-- Fix RLS policies for Fund Bank tables to allow authenticated users to insert/update
-- This migration ensures that authenticated users can sync AMFI data
-- Run this migration in your Supabase dashboard: SQL Editor > New Query > Paste and Run

-- First, ensure RLS is enabled
ALTER TABLE fund_master ENABLE ROW LEVEL SECURITY;
ALTER TABLE nav_history ENABLE ROW LEVEL SECURITY;

-- Drop all existing policies on fund_master to avoid conflicts
DROP POLICY IF EXISTS "Allow authenticated insert on fund_master" ON fund_master;
DROP POLICY IF EXISTS "Allow authenticated update on fund_master" ON fund_master;
DROP POLICY IF EXISTS "Allow authenticated read on fund_master" ON fund_master;

-- Recreate all policies for fund_master
CREATE POLICY "Allow authenticated read on fund_master" ON fund_master
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated insert on fund_master" ON fund_master
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on fund_master" ON fund_master
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Drop and recreate nav_history policies
DROP POLICY IF EXISTS "Allow authenticated insert on nav_history" ON nav_history;
DROP POLICY IF EXISTS "Allow authenticated update on nav_history" ON nav_history;
DROP POLICY IF EXISTS "Allow authenticated read on nav_history" ON nav_history;

ALTER TABLE nav_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow authenticated read on nav_history" ON nav_history
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated insert on nav_history" ON nav_history
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated update on nav_history" ON nav_history
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Also ensure other fund tables have write policies
-- Fund Performance
ALTER TABLE fund_performance ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow authenticated insert on fund_performance" ON fund_performance;
DROP POLICY IF EXISTS "Allow authenticated update on fund_performance" ON fund_performance;
CREATE POLICY "Allow authenticated insert on fund_performance" ON fund_performance
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated update on fund_performance" ON fund_performance
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Fund Metrics
ALTER TABLE fund_metrics ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow authenticated insert on fund_metrics" ON fund_metrics;
DROP POLICY IF EXISTS "Allow authenticated update on fund_metrics" ON fund_metrics;
CREATE POLICY "Allow authenticated insert on fund_metrics" ON fund_metrics
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated update on fund_metrics" ON fund_metrics
    FOR UPDATE USING (auth.role() = 'authenticated');

