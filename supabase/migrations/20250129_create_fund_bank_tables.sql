-- Fund Bank Database Schema
-- Comprehensive mutual fund data management for MFDs

-- 1. Fund Master Table
CREATE TABLE IF NOT EXISTS fund_master (
    scheme_code VARCHAR(20) PRIMARY KEY,
    scheme_name VARCHAR(500) NOT NULL,
    amc_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    sub_category VARCHAR(100),
    fund_type VARCHAR(20) CHECK (fund_type IN ('Equity', 'Debt', 'Hybrid', 'Other')),
    launch_date DATE,
    isin VARCHAR(20),
    is_active BOOLEAN DEFAULT true,
    closure_date DATE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 2. Fund Categories Reference
CREATE TABLE IF NOT EXISTS fund_categories (
    category_id SERIAL PRIMARY KEY,
    fund_type VARCHAR(20) NOT NULL,
    category VARCHAR(50) NOT NULL,
    sub_category VARCHAR(100),
    description TEXT,
    typical_risk VARCHAR(20),
    ideal_horizon VARCHAR(50),
    best_for TEXT,
    not_suitable_for TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 3. NAV History
CREATE TABLE IF NOT EXISTS nav_history (
    id BIGSERIAL PRIMARY KEY,
    scheme_code VARCHAR(20) NOT NULL,
    nav_date DATE NOT NULL,
    nav_value DECIMAL(15,4) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE,
    UNIQUE (scheme_code, nav_date)
);

CREATE INDEX idx_nav_history_scheme_date ON nav_history(scheme_code, nav_date DESC);

-- 4. Fund Performance
CREATE TABLE IF NOT EXISTS fund_performance (
    scheme_code VARCHAR(20) NOT NULL,
    as_of_date DATE NOT NULL,
    return_1m DECIMAL(10,2),
    return_3m DECIMAL(10,2),
    return_6m DECIMAL(10,2),
    return_1y DECIMAL(10,2),
    return_3y DECIMAL(10,2),
    return_5y DECIMAL(10,2),
    return_10y DECIMAL(10,2),
    return_since_inception DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (scheme_code, as_of_date),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

-- 5. Fund Metrics
CREATE TABLE IF NOT EXISTS fund_metrics (
    scheme_code VARCHAR(20) NOT NULL,
    as_of_date DATE NOT NULL,
    aum DECIMAL(15,2), -- in Crores
    expense_ratio DECIMAL(5,2),
    exit_load TEXT,
    minimum_investment DECIMAL(10,2),
    minimum_sip DECIMAL(10,2),
    sharpe_ratio DECIMAL(10,4),
    sortino_ratio DECIMAL(10,4),
    standard_deviation DECIMAL(10,4),
    beta DECIMAL(10,4),
    alpha DECIMAL(10,4),
    r_squared DECIMAL(10,4),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (scheme_code, as_of_date),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

-- 6. Portfolio Holdings
CREATE TABLE IF NOT EXISTS portfolio_holdings (
    id BIGSERIAL PRIMARY KEY,
    scheme_code VARCHAR(20) NOT NULL,
    as_of_date DATE NOT NULL,
    holding_type VARCHAR(20) CHECK (holding_type IN ('Stock', 'Bond', 'Cash', 'Others')),
    security_name VARCHAR(200) NOT NULL,
    isin VARCHAR(20),
    sector VARCHAR(100),
    percentage DECIMAL(10,4) NOT NULL,
    market_value DECIMAL(15,2),
    quantity DECIMAL(15,2),
    created_at TIMESTAMP DEFAULT NOW(),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

CREATE INDEX idx_portfolio_scheme_date ON portfolio_holdings(scheme_code, as_of_date DESC);

-- 7. Asset Allocation
CREATE TABLE IF NOT EXISTS asset_allocation (
    scheme_code VARCHAR(20) NOT NULL,
    as_of_date DATE NOT NULL,
    asset_type VARCHAR(50) NOT NULL,
    sub_type VARCHAR(50),
    percentage DECIMAL(10,4) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (scheme_code, as_of_date, asset_type, sub_type),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

-- 8. Sector Allocation
CREATE TABLE IF NOT EXISTS sector_allocation (
    scheme_code VARCHAR(20) NOT NULL,
    as_of_date DATE NOT NULL,
    sector_name VARCHAR(100) NOT NULL,
    percentage DECIMAL(10,4) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (scheme_code, as_of_date, sector_name),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

-- 9. Fund Risk Profile
CREATE TABLE IF NOT EXISTS fund_risk_profile (
    scheme_code VARCHAR(20) NOT NULL,
    as_of_date DATE NOT NULL,
    risk_o_meter VARCHAR(20),
    volatility_3y DECIMAL(10,4),
    max_drawdown DECIMAL(10,4),
    value_at_risk DECIMAL(10,4),
    downside_capture DECIMAL(10,4),
    upside_capture DECIMAL(10,4),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (scheme_code, as_of_date),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

-- 10. Fund Managers
CREATE TABLE IF NOT EXISTS fund_managers (
    manager_id SERIAL PRIMARY KEY,
    manager_name VARCHAR(200) NOT NULL,
    qualification TEXT,
    experience_years INT,
    bio TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 11. Scheme Managers (Many-to-Many)
CREATE TABLE IF NOT EXISTS scheme_managers (
    scheme_code VARCHAR(20) NOT NULL,
    manager_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    is_current BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (scheme_code, manager_id, start_date),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE,
    FOREIGN KEY (manager_id) REFERENCES fund_managers(manager_id) ON DELETE CASCADE
);

-- 12. Benchmarks
CREATE TABLE IF NOT EXISTS benchmarks (
    benchmark_id SERIAL PRIMARY KEY,
    benchmark_name VARCHAR(200) NOT NULL,
    index_type VARCHAR(50),
    created_at TIMESTAMP DEFAULT NOW()
);

-- 13. Scheme Benchmarks
CREATE TABLE IF NOT EXISTS scheme_benchmarks (
    scheme_code VARCHAR(20) NOT NULL,
    benchmark_id INT NOT NULL,
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (scheme_code, benchmark_id),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE,
    FOREIGN KEY (benchmark_id) REFERENCES benchmarks(benchmark_id) ON DELETE CASCADE
);

-- 14. Fund Alerts (for tracking changes)
CREATE TABLE IF NOT EXISTS fund_alerts (
    id BIGSERIAL PRIMARY KEY,
    scheme_code VARCHAR(20) NOT NULL,
    alert_type VARCHAR(50) NOT NULL, -- 'manager_change', 'category_change', 'expense_increase', 'aum_change', etc.
    alert_message TEXT NOT NULL,
    old_value TEXT,
    new_value TEXT,
    alert_date DATE NOT NULL,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW(),
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

CREATE INDEX idx_fund_alerts_scheme ON fund_alerts(scheme_code, alert_date DESC);
CREATE INDEX idx_fund_alerts_unread ON fund_alerts(is_read, alert_date DESC);

-- 15. Client Fund Holdings (link funds to clients)
CREATE TABLE IF NOT EXISTS client_fund_holdings (
    id BIGSERIAL PRIMARY KEY,
    client_id TEXT NOT NULL,
    scheme_code VARCHAR(20) NOT NULL,
    purchase_date DATE NOT NULL,
    purchase_nav DECIMAL(15,4) NOT NULL,
    units DECIMAL(15,4) NOT NULL,
    investment_amount DECIMAL(15,2) NOT NULL,
    is_sip BOOLEAN DEFAULT false,
    sip_frequency VARCHAR(20), -- 'monthly', 'quarterly'
    sip_amount DECIMAL(10,2),
    is_active BOOLEAN DEFAULT true,
    redemption_date DATE,
    redemption_nav DECIMAL(15,4),
    redemption_amount DECIMAL(15,2),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE
);

CREATE INDEX idx_client_fund_holdings_client ON client_fund_holdings(client_id, is_active);

-- 16. Fund Watchlist (for MFDs to track funds)
CREATE TABLE IF NOT EXISTS fund_watchlist (
    id BIGSERIAL PRIMARY KEY,
    mfd_id UUID NOT NULL,
    scheme_code VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    FOREIGN KEY (mfd_id) REFERENCES mfds(id) ON DELETE CASCADE,
    FOREIGN KEY (scheme_code) REFERENCES fund_master(scheme_code) ON DELETE CASCADE,
    UNIQUE (mfd_id, scheme_code)
);

-- Enable Row Level Security
ALTER TABLE fund_master ENABLE ROW LEVEL SECURITY;
ALTER TABLE nav_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE fund_performance ENABLE ROW LEVEL SECURITY;
ALTER TABLE fund_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolio_holdings ENABLE ROW LEVEL SECURITY;
ALTER TABLE asset_allocation ENABLE ROW LEVEL SECURITY;
ALTER TABLE sector_allocation ENABLE ROW LEVEL SECURITY;
ALTER TABLE fund_risk_profile ENABLE ROW LEVEL SECURITY;
ALTER TABLE fund_alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE client_fund_holdings ENABLE ROW LEVEL SECURITY;
ALTER TABLE fund_watchlist ENABLE ROW LEVEL SECURITY;

-- RLS Policies - Allow all authenticated users to read fund data
CREATE POLICY "Allow authenticated read on fund_master" ON fund_master
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated read on nav_history" ON nav_history
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated read on fund_performance" ON fund_performance
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated read on fund_metrics" ON fund_metrics
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated read on portfolio_holdings" ON portfolio_holdings
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated read on asset_allocation" ON asset_allocation
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated read on sector_allocation" ON sector_allocation
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Allow authenticated read on fund_risk_profile" ON fund_risk_profile
    FOR SELECT USING (auth.role() = 'authenticated');

-- RLS for client fund holdings - users can only see their own clients
CREATE POLICY "MFDs can view their client fund holdings" ON client_fund_holdings
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM clients c
            WHERE c.id = client_fund_holdings.client_id
            AND c.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "MFDs can insert their client fund holdings" ON client_fund_holdings
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM clients c
            WHERE c.id = client_fund_holdings.client_id
            AND c.assigned_mfd_user_id = auth.uid()
        )
    );

CREATE POLICY "MFDs can update their client fund holdings" ON client_fund_holdings
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM clients c
            WHERE c.id = client_fund_holdings.client_id
            AND c.assigned_mfd_user_id = auth.uid()
        )
    );

-- RLS for watchlist - users can only see their own watchlist
CREATE POLICY "Users can view their own watchlist" ON fund_watchlist
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM mfds m
            WHERE m.id = fund_watchlist.mfd_id
            AND m.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can manage their own watchlist" ON fund_watchlist
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM mfds m
            WHERE m.id = fund_watchlist.mfd_id
            AND m.user_id = auth.uid()
        )
    );

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add triggers for updated_at
CREATE TRIGGER update_fund_master_updated_at BEFORE UPDATE ON fund_master
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_fund_performance_updated_at BEFORE UPDATE ON fund_performance
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_fund_metrics_updated_at BEFORE UPDATE ON fund_metrics
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_fund_risk_profile_updated_at BEFORE UPDATE ON fund_risk_profile
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_client_fund_holdings_updated_at BEFORE UPDATE ON client_fund_holdings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

