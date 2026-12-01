-- ============================================================================
-- LokSangam OS - 17: Deferred Cross-Schema Foreign Keys & Discovery Indexes
-- Resolves circular module dependencies cleanly without breaking load order.
-- ============================================================================

-- Platform -> Identity
ALTER TABLE platform.system_settings
    ADD CONSTRAINT fk_platform_settings_updated_by
    FOREIGN KEY (updated_by) REFERENCES identity.users(id);

ALTER TABLE platform.files
    ADD CONSTRAINT fk_platform_files_uploaded_by
    FOREIGN KEY (uploaded_by) REFERENCES identity.users(id);

ALTER TABLE platform.file_versions
    ADD CONSTRAINT fk_platform_file_versions_uploaded_by
    FOREIGN KEY (uploaded_by) REFERENCES identity.users(id);

ALTER TABLE platform.file_links
    ADD CONSTRAINT fk_platform_file_links_linked_by
    FOREIGN KEY (linked_by) REFERENCES identity.users(id);

ALTER TABLE platform.file_access_policies
    ADD CONSTRAINT fk_platform_file_policies_created_by
    FOREIGN KEY (created_by) REFERENCES identity.users(id);

-- Identity -> Geography & Organisations
ALTER TABLE identity.user_addresses
    ADD CONSTRAINT fk_identity_addresses_admin_unit
    FOREIGN KEY (administrative_unit_id) REFERENCES geography.administrative_units(id);

ALTER TABLE identity.user_qualifications
    ADD CONSTRAINT fk_identity_qualifications_org
    FOREIGN KEY (institution_organisation_id) REFERENCES organisations.organisations(id);

ALTER TABLE identity.user_experiences
    ADD CONSTRAINT fk_identity_experiences_org
    FOREIGN KEY (organisation_id) REFERENCES organisations.organisations(id);

-- Organisations -> Trust
ALTER TABLE organisations.organisation_verifications
    ADD CONSTRAINT fk_org_verifications_request
    FOREIGN KEY (verification_request_id) REFERENCES trust.verification_requests(id);

-- Communities -> Missions & Platform Events
ALTER TABLE communities.community_needs
    ADD CONSTRAINT fk_comm_needs_mission
    FOREIGN KEY (linked_mission_id) REFERENCES missions.missions(id);

ALTER TABLE communities.community_events
    ADD CONSTRAINT fk_comm_events_platform_event
    FOREIGN KEY (platform_event_id) REFERENCES platform.events(id);

-- Domains -> Trust Consent
ALTER TABLE domains.health_referrals
    ADD CONSTRAINT fk_domains_health_referrals_consent
    FOREIGN KEY (consent_record_id) REFERENCES trust.consent_records(id);

-- Media -> Platform Events
ALTER TABLE media.stories
    ADD CONSTRAINT fk_media_stories_event
    FOREIGN KEY (event_id) REFERENCES platform.events(id);

-- Trust -> Trust Approvals / Evidence
ALTER TABLE trust.audit_logs
    ADD CONSTRAINT fk_trust_audit_approval
    FOREIGN KEY (approval_id) REFERENCES trust.approval_records(id);

-- Additional Section 22.1 Discovery & Spatial Indexes
CREATE INDEX IF NOT EXISTS idx_identity_user_addresses_unit
    ON identity.user_addresses (administrative_unit_id)
    WHERE administrative_unit_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_domains_civic_issues_unit_status
    ON domains.civic_issues (administrative_unit_id, status);

CREATE INDEX IF NOT EXISTS idx_domains_waterbodies_earth
    ON domains.waterbodies
    USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_domains_waste_sites_earth
    ON domains.waste_sites
    USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_education_student_projects_mission
    ON education.student_projects (mission_id)
    WHERE mission_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_enterprise_orders_enterprise_status
    ON enterprise.business_orders (enterprise_id, status, ordered_at DESC);

CREATE INDEX IF NOT EXISTS idx_finance_ledger_mission
    ON finance.ledger_entries (mission_id, posted_at)
    WHERE mission_id IS NOT NULL;
