-- ================================================
-- SUPABASE DATABASE SCHEMA
-- AEO Agency Autonomous System
-- ================================================

-- 1. CAMPAIGNS TABLE
CREATE TABLE campaigns (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    niche TEXT NOT NULL,
    location TEXT NOT NULL,
    status TEXT DEFAULT 'RUNNING',
    emails_sent INTEGER DEFAULT 0,
    replies INTEGER DEFAULT 0,
    leads_found INTEGER DEFAULT 0,
    conversions INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 2. LEADS TABLE
CREATE TABLE leads (
    id SERIAL PRIMARY KEY,
    campaign_id INTEGER REFERENCES campaigns(id),
    company TEXT NOT NULL,
    niche TEXT,
    city TEXT,
    website TEXT,
    email TEXT,
    contact_name TEXT,
    status TEXT DEFAULT 'NEW',
    score INTEGER,
    contacted_at TIMESTAMP,
    paid_at TIMESTAMP,
    fulfilled_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 3. JOBS (Fulfillment) TABLE  
CREATE TABLE jobs (
    id SERIAL PRIMARY KEY,
    lead_id INTEGER REFERENCES leads(id),
    job_type TEXT DEFAULT 'AEO_CONTENT',
    status TEXT DEFAULT 'PENDING',
    input_data JSONB,
    output_data JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    completed_at TIMESTAMP
);

-- 4. TRANSACTIONS TABLE
CREATE TABLE transactions (
    id SERIAL PRIMARY KEY,
    lead_id INTEGER REFERENCES leads(id),
    stripe_payment_id TEXT,
    amount DECIMAL(10, 2),
    currency TEXT DEFAULT 'USD',
    status TEXT DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT NOW()
);

-- 5. ENABLE ROW LEVEL SECURITY
ALTER TABLE campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

-- 6. CREATE POLICIES (Allow all for service role)
CREATE POLICY "Enable all for service role" ON campaigns
    FOR ALL USING (true);
CREATE POLICY "Enable all for service role" ON leads
    FOR ALL USING (true);
CREATE POLICY "Enable all for service role" ON jobs
    FOR ALL USING (true);
CREATE POLICY "Enable all for service role" ON transactions
    FOR ALL USING (true);

-- 7. CREATE INDEXES
CREATE INDEX idx_leads_campaign ON leads(campaign_id);
CREATE INDEX idx_leads_status ON leads(status);
CREATE INDEX idx_jobs_lead ON jobs(lead_id);
CREATE INDEX idx_transactions_lead ON transactions(lead_id);

-- 8. INSERT SAMPLE DATA (for testing)
INSERT INTO campaigns (name, niche, location, status, emails_sent, replies, leads_found)
VALUES 
    ('Plumbers in NY', 'Plumber', 'New York', 'Running', 120, 5, 35),
    ('Dentists in LA', 'Dentist', 'Los Angeles', 'Paused', 45, 1, 18);

INSERT INTO leads (campaign_id, company, niche, city, status, score)
VALUES
    (1, 'Joe''s Plumbing', 'Plumber', 'New York', 'New', 85),
    (1, 'Elite Dental', 'Dentist', 'Los Angeles', 'Contacted', 92),
    (2, 'Tech Solutions', 'IT Support', 'Austin', 'Converted', 99);
