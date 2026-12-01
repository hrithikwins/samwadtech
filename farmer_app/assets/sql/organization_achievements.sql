-- Table for organization achievements and badges
CREATE TABLE IF NOT EXISTS organization_achievements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id VARCHAR(100) NOT NULL,
    badge_name VARCHAR(100) NOT NULL,
    badge_description TEXT,
    criteria_met_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(org_id, badge_name)
);

-- Organization Reputation framework foundation (metrics placeholders)
ALTER TABLE institutional_governance ADD COLUMN IF NOT EXISTS volunteer_hours_total INTEGER DEFAULT 0;
ALTER TABLE institutional_governance ADD COLUMN IF NOT EXISTS events_hosted_total INTEGER DEFAULT 0;
ALTER TABLE institutional_governance ADD COLUMN IF NOT EXISTS active_members_count INTEGER DEFAULT 0;
