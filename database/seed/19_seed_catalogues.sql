-- ============================================================================
-- LokSangam OS - 19: Seed Reference Catalogues (Idempotent)
-- Populates languages, polymorphic registry, role families, roles, permissions,
-- SoD rules, skills, org/community types, mission domains & statuses, and KPIs.
-- ============================================================================

-- 1. Languages (Section 18.5)
INSERT INTO platform.languages (code, iso_639_1, iso_639_3, name, native_name, script, is_rtl, display_order) VALUES
    ('en', 'en', 'eng', 'English', 'English', 'Latin', FALSE, 1),
    ('hi', 'hi', 'hin', 'Hindi', 'हिन्दी', 'Devanagari', FALSE, 2),
    ('mr', 'mr', 'mar', 'Marathi', 'मराठी', 'Devanagari', FALSE, 3),
    ('gu', 'gu', 'guj', 'Gujarati', 'ગુજરાતી', 'Gujarati', FALSE, 4),
    ('gon', NULL, 'gon', 'Gondi', 'गोंडी', 'Devanagari', FALSE, 5),
    ('bhb', NULL, 'bhb', 'Bhili', 'भीली', 'Devanagari', FALSE, 6),
    ('malwi', NULL, NULL, 'Malwi', 'मालवी', 'Devanagari', FALSE, 7),
    ('nimadi', NULL, NULL, 'Nimadi', 'निमाड़ी', 'Devanagari', FALSE, 8),
    ('bundeli', NULL, NULL, 'Bundeli', 'बुन्देली', 'Devanagari', FALSE, 9),
    ('bagheli', NULL, NULL, 'Bagheli', 'बघेली', 'Devanagari', FALSE, 10)
ON CONFLICT (code) DO NOTHING;

-- 2. Controlled Polymorphic Entity Registry (Section 26.3)
INSERT INTO platform.polymorphic_entity_registry (entity_type, schema_name, table_name, description) VALUES
    ('user', 'identity', 'users', 'Individual platform user'),
    ('organisation', 'organisations', 'organisations', 'Formal legal institution or business'),
    ('community', 'communities', 'communities', 'Village, artisan or interest community'),
    ('administrative_unit', 'geography', 'administrative_units', 'Official geographic administrative boundary'),
    ('mission', 'missions', 'missions', 'Development mission or project'),
    ('mission_evidence', 'missions', 'mission_evidence', 'Mission evidence submission'),
    ('student_project', 'education', 'student_projects', 'Academic student project'),
    ('enterprise', 'enterprise', 'enterprise_profiles', 'Rural business, MSME or artisan enterprise'),
    ('story', 'media', 'stories', 'LokSangam Lok published or draft story'),
    ('campaign', 'media', 'campaigns', 'Regional media or awareness campaign'),
    ('partnership', 'partnerships', 'partnerships', 'Multi-party institutional partnership'),
    ('partnership_agreement', 'partnerships', 'partnership_agreements', 'MoU or grant agreement'),
    ('event', 'platform', 'events', 'Platform or community event'),
    ('discussion', 'platform', 'discussions', 'Topic-based group discussion'),
    ('message', 'platform', 'messages', 'Private or channel message'),
    ('knowledge_record', 'trust', 'knowledge_records', 'Community or tribal knowledge record'),
    ('civic_issue', 'domains', 'civic_issues', 'Reported local civic issue'),
    ('public_asset', 'domains', 'public_assets', 'Public infrastructure or community asset'),
    ('farm_plot', 'domains', 'farm_plots', 'Agricultural farm plot')
ON CONFLICT (entity_type) DO NOTHING;

-- 3. File Categories, Notification Channels & Event Types
INSERT INTO platform.file_categories (code, name, description, default_visibility) VALUES
    ('profile_media', 'Profile Media', 'User, organisation and community avatars or banners', 'public'),
    ('mission_evidence', 'Mission Evidence', 'Field photographs, videos and verification documents', 'scoped'),
    ('organisation_document', 'Organisation Documents', 'Registration certificates, 12A/80G/CSR/Udyam filings', 'restricted'),
    ('agreement', 'Partnership Agreements', 'Signed MoUs, grant letters and institutional contracts', 'restricted'),
    ('story_media', 'Story Media', 'LokSangam Lok articles, photos and videos', 'public'),
    ('financial_receipt', 'Financial Receipts', 'Invoices, vouchers and payment receipts', 'restricted'),
    ('knowledge_record', 'Community Knowledge Assets', 'Traditional and cultural documentation subject to community consent', 'restricted')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.notification_channels (code, name) VALUES
    ('in_app', 'In-App Notification'),
    ('email', 'Email'),
    ('sms', 'SMS'),
    ('push', 'Mobile Push Notification'),
    ('whatsapp', 'WhatsApp')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.event_types (code, name, description) VALUES
    ('village_meeting', 'Village Meeting', 'Local community coordination or planning meeting'),
    ('gram_sabha_awareness', 'Gram Sabha Awareness Session', 'Public awareness and participatory session'),
    ('workshop', 'Skill & Training Workshop', 'Hands-on workshop or training drive'),
    ('haat', 'Haat / Local Market Fair', 'Artisan, FPO and MSME market exhibition'),
    ('conference', 'Regional Conference / Summit', 'Multi-stakeholder review or summit'),
    ('college_activity', 'College / Campus Activity', 'NSS, rural credit orientation or student fieldwork briefing'),
    ('health_camp', 'Health Camp / Outreach', 'Preventive health awareness and screening camp'),
    ('campaign_event', 'Media Campaign Event', 'LokSangam Lok creator or ambassador event')
ON CONFLICT (code) DO NOTHING;

-- 4. Hierarchical Skill Catalogue (Section 3.2)
INSERT INTO identity.skill_categories (code, name, hierarchy_path, display_order) VALUES
    ('agriculture', 'Agriculture', 'agriculture', 1),
    ('technology', 'Technology', 'technology', 2),
    ('education', 'Education', 'education', 3),
    ('business', 'Business', 'business', 4),
    ('environment', 'Environment', 'environment', 5),
    ('civic_governance', 'Civic & Governance', 'civic_governance', 6),
    ('health_wellbeing', 'Health & Wellbeing', 'health_wellbeing', 7),
    ('arts_craft', 'Arts, Craft & Culture', 'arts_craft', 8)
ON CONFLICT (code) DO NOTHING;

INSERT INTO identity.skills (category_id, code, name)
SELECT c.id, s.code, s.name
FROM (VALUES
    ('agriculture', 'organic_farming', 'Organic Farming'),
    ('agriculture', 'agroforestry', 'Agroforestry'),
    ('agriculture', 'fpo_management', 'FPO Management'),
    ('agriculture', 'food_processing', 'Food Processing'),
    ('technology', 'software_development', 'Software Development'),
    ('technology', 'data_entry', 'Data Entry'),
    ('technology', 'cybersecurity', 'Cybersecurity'),
    ('technology', 'digital_marketing', 'Digital Marketing'),
    ('education', 'teaching', 'Teaching'),
    ('education', 'research', 'Research'),
    ('education', 'mentoring', 'Mentoring'),
    ('business', 'accounting', 'Accounting'),
    ('business', 'sales', 'Sales'),
    ('business', 'entrepreneurship', 'Entrepreneurship'),
    ('environment', 'watershed_management', 'Watershed Management'),
    ('environment', 'waste_management', 'Waste Management'),
    ('environment', 'biodiversity_documentation', 'Biodiversity Documentation'),
    ('arts_craft', 'bamboo_craft', 'Bamboo Craft'),
    ('arts_craft', 'traditional_art', 'Traditional & Tribal Art'),
    ('arts_craft', 'storytelling_media', 'Community Storytelling & Media')
) AS s(cat_code, code, name)
JOIN identity.skill_categories c ON c.code = s.cat_code
ON CONFLICT (code) DO NOTHING;

-- 5. Role Families & Full Role Catalogue (Sections 4.1 & 19)
INSERT INTO access.role_families (code, name, display_order) VALUES
    ('platform_admin', 'Platform Administration', 1),
    ('regional_governance', 'Regional Governance', 2),
    ('community', 'Community Roles', 3),
    ('education', 'Education Network', 4),
    ('influencer_media', 'Influencer and Media Network', 5),
    ('ngo_trust', 'NGO and Trust Network', 6),
    ('business', 'Business Network', 7),
    ('public_institutional', 'Public and Institutional Network', 8),
    ('domain_specialists', 'Domain Specialists', 9),
    ('mission_execution', 'Mission Execution', 10)
ON CONFLICT (code) DO NOTHING;

INSERT INTO access.roles (family_id, code, name, typical_scope_type, is_system_role)
SELECT f.id, r.code, r.name, r.scope_type, r.is_sys
FROM (VALUES
    -- A. Platform Administration
    ('platform_admin', 'super_admin', 'Super Administrator', 'platform', TRUE),
    ('platform_admin', 'platform_admin', 'Platform Administrator', 'platform', TRUE),
    ('platform_admin', 'platform_operations_manager', 'Platform Operations Manager', 'platform', TRUE),
    ('platform_admin', 'security_admin', 'Security Administrator', 'platform', TRUE),
    ('platform_admin', 'data_protection_officer', 'Data Protection Officer', 'platform', TRUE),
    ('platform_admin', 'support_admin', 'Support Administrator', 'platform', TRUE),
    -- B. Regional Governance
    ('regional_governance', 'state_coordinator', 'State Coordinator', 'state', FALSE),
    ('regional_governance', 'state_programme_lead', 'State Programme Lead', 'state', FALSE),
    ('regional_governance', 'state_domain_lead', 'State Domain Lead', 'state', FALSE),
    ('regional_governance', 'district_coordinator', 'District Coordinator', 'district', FALSE),
    ('regional_governance', 'district_domain_coordinator', 'District Domain Coordinator', 'district', FALSE),
    ('regional_governance', 'district_partnership_lead', 'District Partnership Lead', 'district', FALSE),
    ('regional_governance', 'block_coordinator', 'Block Coordinator', 'block', FALSE),
    ('regional_governance', 'community_facilitator', 'Community Facilitator', 'village', FALSE),
    -- C. Community Roles
    ('community', 'community_founder', 'Community Founder', 'community', FALSE),
    ('community', 'community_admin', 'Community Administrator', 'community', FALSE),
    ('community', 'community_leader', 'Community Leader', 'community', FALSE),
    ('community', 'community_representative', 'Community Representative', 'community', FALSE),
    ('community', 'community_member', 'Community Member', 'community', FALSE),
    ('community', 'community_volunteer', 'Community Volunteer', 'community', FALSE),
    ('community', 'knowledge_holder', 'Community Knowledge Holder', 'community', FALSE),
    -- D. Education Network
    ('education', 'institution_admin', 'Institution Administrator', 'institution', FALSE),
    ('education', 'principal_director', 'Principal / Director', 'institution', FALSE),
    ('education', 'faculty_coordinator', 'Faculty Coordinator', 'institution', FALSE),
    ('education', 'faculty_mentor', 'Faculty Mentor', 'institution', FALSE),
    ('education', 'student_coordinator', 'Student Coordinator', 'institution', FALSE),
    ('education', 'student', 'Student', 'institution', FALSE),
    ('education', 'researcher', 'Researcher', 'institution', FALSE),
    ('education', 'academic_evaluator', 'Academic Evaluator', 'institution', FALSE),
    -- E. Influencer & Media Network
    ('influencer_media', 'media_director', 'Network Director', 'platform', FALSE),
    ('influencer_media', 'regional_ambassador', 'Regional Ambassador', 'state', FALSE),
    ('influencer_media', 'district_ambassador', 'District Ambassador', 'district', FALSE),
    ('influencer_media', 'cultural_ambassador', 'Cultural Ambassador', 'state', FALSE),
    ('influencer_media', 'youth_ambassador', 'Youth Ambassador', 'district', FALSE),
    ('influencer_media', 'enterprise_ambassador', 'Enterprise Ambassador', 'district', FALSE),
    ('influencer_media', 'environment_ambassador', 'Environment Ambassador', 'district', FALSE),
    ('influencer_media', 'community_journalist', 'Community Journalist', 'community', FALSE),
    ('influencer_media', 'content_creator', 'Content Creator', 'campaign', FALSE),
    ('influencer_media', 'media_editor', 'Media Editor', 'campaign', FALSE),
    -- F. NGO & Trust Network
    ('ngo_trust', 'organisation_admin', 'Organisation Administrator', 'organisation', FALSE),
    ('ngo_trust', 'ngo_director', 'NGO Director', 'organisation', FALSE),
    ('ngo_trust', 'programme_manager', 'Programme Manager', 'organisation', FALSE),
    ('ngo_trust', 'field_coordinator', 'Field Coordinator', 'organisation', FALSE),
    ('ngo_trust', 'project_manager', 'Project Manager', 'organisation', FALSE),
    ('ngo_trust', 'volunteer_manager', 'Volunteer Manager', 'organisation', FALSE),
    ('ngo_trust', 'trustee', 'Trustee', 'organisation', FALSE),
    ('ngo_trust', 'foundation_representative', 'Foundation Representative', 'organisation', FALSE),
    -- G. Business Network
    ('business', 'business_owner', 'Business Owner', 'organisation', FALSE),
    ('business', 'business_admin', 'Business Administrator', 'organisation', FALSE),
    ('business', 'msme_manager', 'MSME Manager', 'organisation', FALSE),
    ('business', 'supplier', 'Supplier', 'organisation', FALSE),
    ('business', 'buyer', 'Buyer', 'organisation', FALSE),
    ('business', 'employer', 'Employer', 'organisation', FALSE),
    ('business', 'csr_manager', 'CSR Manager', 'organisation', FALSE),
    ('business', 'corporate_partner', 'Corporate Partner', 'organisation', FALSE),
    -- H. Public & Institutional Network
    ('public_institutional', 'government_liaison', 'Government Liaison', 'district', FALSE),
    ('public_institutional', 'public_institution_representative', 'Public Institution Representative', 'organisation', FALSE),
    ('public_institutional', 'panchayat_liaison', 'Panchayat Liaison', 'gram_panchayat', FALSE),
    ('public_institutional', 'municipal_liaison', 'Municipal Liaison', 'urban_local_body', FALSE),
    ('public_institutional', 'departmental_representative', 'Departmental Representative', 'district', FALSE),
    ('public_institutional', 'forest_department_liaison', 'Forest Department Liaison', 'district', FALSE),
    ('public_institutional', 'institutional_observer', 'Institutional Observer', 'district', FALSE),
    -- I. Domain Specialists
    ('domain_specialists', 'agriculture_expert', 'Agriculture Expert', 'district', FALSE),
    ('domain_specialists', 'fpo_coordinator', 'FPO Coordinator', 'organisation', FALSE),
    ('domain_specialists', 'civic_expert', 'Civic Expert', 'district', FALSE),
    ('domain_specialists', 'governance_researcher', 'Governance Researcher', 'district', FALSE),
    ('domain_specialists', 'msme_expert', 'MSME Expert', 'district', FALSE),
    ('domain_specialists', 'skill_trainer', 'Skill Trainer', 'programme', FALSE),
    ('domain_specialists', 'environmental_expert', 'Environmental Expert', 'district', FALSE),
    ('domain_specialists', 'health_professional', 'Health Professional', 'organisation', FALSE),
    ('domain_specialists', 'medical_innovation_expert', 'Medical Innovation Expert', 'programme', FALSE),
    -- J. Mission Execution
    ('mission_execution', 'mission_owner', 'Mission Owner', 'mission', FALSE),
    ('mission_execution', 'mission_manager', 'Mission Manager', 'mission', FALSE),
    ('mission_execution', 'mission_coordinator', 'Mission Coordinator', 'mission', FALSE),
    ('mission_execution', 'task_assignee', 'Task Assignee', 'mission', FALSE),
    ('mission_execution', 'mission_contributor', 'Mission Contributor', 'mission', FALSE),
    ('mission_execution', 'mission_reviewer', 'Mission Reviewer', 'mission', FALSE),
    ('mission_execution', 'impact_verifier', 'Impact Verifier', 'mission', FALSE),
    ('mission_execution', 'financial_approver', 'Financial Approver', 'mission', FALSE)
) AS r(family_code, code, name, scope_type, is_sys)
JOIN access.role_families f ON f.code = r.family_code
ON CONFLICT (code) DO NOTHING;

-- 6. Atomic Action Permissions (Section 4.5)
INSERT INTO access.permissions (code, resource, action, description, is_sensitive) VALUES
    ('user.view', 'user', 'view', 'View user basic profile', FALSE),
    ('user.update', 'user', 'update', 'Update user profile details', FALSE),
    ('user.view_sensitive', 'user', 'view_sensitive', 'View restricted personal attributes (DOB, emergency contacts)', TRUE),
    ('community.create', 'community', 'create', 'Create a community record', FALSE),
    ('community.view', 'community', 'view', 'View community records', FALSE),
    ('community.update', 'community', 'update', 'Update community profile and details', FALSE),
    ('community.manage_members', 'community', 'manage_members', 'Approve or manage community memberships', FALSE),
    ('mission.create', 'mission', 'create', 'Create a new development mission', FALSE),
    ('mission.view', 'mission', 'view', 'View mission details', FALSE),
    ('mission.update', 'mission', 'update', 'Edit mission metadata, tasks and milestones', FALSE),
    ('mission.assign', 'mission', 'assign', 'Assign participants and tasks within a mission', FALSE),
    ('mission.approve', 'mission', 'approve', 'Approve mission workflow transitions', TRUE),
    ('mission.close', 'mission', 'close', 'Close a completed mission', TRUE),
    ('mission.verify', 'mission', 'verify', 'Independently verify mission outcomes and evidence', TRUE),
    ('organisation.create', 'organisation', 'create', 'Register an organisation', FALSE),
    ('organisation.verify', 'organisation', 'verify', 'Verify organisation registration and credentials', TRUE),
    ('organisation.manage_members', 'organisation', 'manage_members', 'Manage organisation members and designations', FALSE),
    ('finance.create_budget', 'finance', 'create_budget', 'Create or revise mission budgets', FALSE),
    ('finance.approve_payment', 'finance', 'approve_payment', 'Approve disbursements and expenses', TRUE),
    ('finance.view_transactions', 'finance', 'view_transactions', 'View financial commitments, payments and ledger', TRUE),
    ('media.publish', 'media', 'publish', 'Publish LokSangam Lok stories and releases', FALSE),
    ('media.moderate', 'media', 'moderate', 'Review, edit or take down stories', TRUE),
    ('education.assess_project', 'education', 'assess_project', 'Evaluate student and rural credit projects', FALSE),
    ('education.award_credits', 'education', 'award_credits', 'Approve official academic credits', TRUE),
    ('trust.manage_consent', 'trust', 'manage_consent', 'Manage consent and knowledge access policies', TRUE),
    ('trust.view_audit', 'trust', 'view_audit', 'Inspect immutable audit and data access logs', TRUE)
ON CONFLICT (code) DO NOTHING;

-- Baseline role-permission mappings for key roles
INSERT INTO access.role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM access.roles r
CROSS JOIN access.permissions p
WHERE r.code = 'super_admin'
ON CONFLICT DO NOTHING;

INSERT INTO access.role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM access.roles r
JOIN access.permissions p ON p.code IN ('mission.create', 'mission.view', 'mission.update', 'mission.assign', 'finance.create_budget')
WHERE r.code IN ('mission_owner', 'mission_manager')
ON CONFLICT DO NOTHING;

INSERT INTO access.role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM access.roles r
JOIN access.permissions p ON p.code IN ('mission.view', 'mission.verify')
WHERE r.code = 'impact_verifier'
ON CONFLICT DO NOTHING;

INSERT INTO access.role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM access.roles r
JOIN access.permissions p ON p.code IN ('finance.approve_payment', 'finance.view_transactions')
WHERE r.code = 'financial_approver'
ON CONFLICT DO NOTHING;

-- Separation of Duty Rules (Section 4.1 & 19)
INSERT INTO access.role_conflicts (role_a_id, role_b_id, conflict_scope, enforcement_mode, rationale)
SELECT ra.id, rb.id, 'same_mission', 'block', c.rationale
FROM (VALUES
    ('financial_approver', 'impact_verifier', 'Independent impact verification must be separated from financial approval authority.'),
    ('mission_manager', 'impact_verifier', 'A mission manager cannot independently verify their own completed mission.'),
    ('mission_owner', 'impact_verifier', 'A mission owner cannot serve as the independent outcome verifier for the same mission.')
) AS c(code_a, code_b, rationale)
JOIN access.roles ra ON ra.code = c.code_a
JOIN access.roles rb ON rb.code = c.code_b
ON CONFLICT DO NOTHING;

-- 7. Organisation Types (Section 5.1)
INSERT INTO organisations.organisation_types (category, code, name) VALUES
    ('non_profit', 'ngo', 'NGO'),
    ('non_profit', 'charitable_trust', 'Charitable Trust'),
    ('non_profit', 'foundation', 'Foundation'),
    ('non_profit', 'society', 'Society'),
    ('education', 'school', 'School'),
    ('education', 'college', 'College'),
    ('education', 'university', 'University'),
    ('education', 'iti', 'ITI'),
    ('education', 'research_institution', 'Research Institution'),
    ('business', 'company', 'Company'),
    ('business', 'msme', 'MSME'),
    ('business', 'startup', 'Startup'),
    ('business', 'producer_company', 'Producer Company'),
    ('business', 'cooperative', 'Cooperative'),
    ('agriculture', 'fpo', 'FPO (Farmer Producer Organisation)'),
    ('agriculture', 'farmer_cooperative', 'Farmer Cooperative'),
    ('agriculture', 'producer_collective', 'Producer Collective'),
    ('public_institution', 'government_department', 'Government Department'),
    ('public_institution', 'panchayat', 'Panchayat'),
    ('public_institution', 'municipality', 'Municipality'),
    ('public_institution', 'public_educational_institution', 'Public Educational Institution'),
    ('community_institution', 'community_centre', 'Community Centre'),
    ('community_institution', 'cultural_institution', 'Cultural Institution'),
    ('community_institution', 'religious_institution', 'Religious Institution')
ON CONFLICT (code) DO NOTHING;

-- 8. Community Types (Section 6.1)
INSERT INTO communities.community_types (category, code, name) VALUES
    ('geographic', 'village_community', 'Village Community'),
    ('geographic', 'ward_community', 'Ward Community'),
    ('geographic', 'neighbourhood_community', 'Neighbourhood Community'),
    ('geographic', 'regional_community', 'Regional Community'),
    ('interest', 'farmer_community', 'Farmer Community'),
    ('interest', 'artisan_community', 'Artisan Community'),
    ('interest', 'youth_community', 'Youth Community'),
    ('interest', 'cultural_community', 'Cultural Community'),
    ('interest', 'environmental_community', 'Environmental Community'),
    ('professional', 'educator_network', 'Educator Network'),
    ('professional', 'researcher_network', 'Researcher Network'),
    ('professional', 'entrepreneur_network', 'Entrepreneur Network'),
    ('professional', 'influencer_network', 'Influencer Network'),
    ('mission', 'project_group', 'Project Group'),
    ('mission', 'volunteer_group', 'Volunteer Group'),
    ('mission', 'local_development_group', 'Local Development Group')
ON CONFLICT (code) DO NOTHING;

-- 9. Mission Domains, Types, Statuses, Workflow Transitions & Requirement Types (Sec 8)
INSERT INTO missions.mission_domains (code, name, local_brand_name, display_order) VALUES
    ('agriculture', 'Agriculture & Allied Livelihoods', 'Krishi', 1),
    ('civic', 'Civic Governance & Public Infrastructure', 'Civic', 2),
    ('enterprise', 'MSME, Artisans & Rural Enterprise', 'Udyam', 3),
    ('education', 'Education, Mentoring & Skilling', 'Kaushal', 4),
    ('environment', 'Environment, Water & Clean Energy', 'Green', 5),
    ('health', 'Health & Medical Innovation', 'Swasthya', 6),
    ('media_culture', 'Storytelling, Culture & Heritage', 'LokSangam Lok', 7)
ON CONFLICT (code) DO NOTHING;

INSERT INTO missions.mission_types (code, name, workflow_complexity) VALUES
    ('village_development', 'Village Development Project', 'formal_public'),
    ('fpo_initiative', 'FPO Formation & Market Initiative', 'standard'),
    ('solar_it_lab', 'Community Solar IT Lab & BPO Centre', 'standard'),
    ('student_fieldwork', 'Student Fieldwork & Rural Credit Project', 'lightweight'),
    ('water_restoration', 'Stepwell / Waterbody Restoration', 'formal_public'),
    ('tribal_enterprise', 'Tribal Artisan & Heritage Enterprise', 'standard'),
    ('waste_campaign', 'Waste Management & Circularity Campaign', 'lightweight'),
    ('health_outreach', 'Health Awareness & Preventive Outreach', 'standard')
ON CONFLICT (code) DO NOTHING;

INSERT INTO missions.mission_statuses (code, label, phase_order, is_terminal, description) VALUES
    ('draft', 'Draft', 1, FALSE, 'Initial mission proposal being prepared'),
    ('submitted', 'Submitted', 2, FALSE, 'Submitted for review and validation'),
    ('community_validation', 'Community Validation', 3, FALSE, 'Undergoing local community consultation/validation'),
    ('feasibility_review', 'Feasibility Review', 4, FALSE, 'Technical and operational feasibility check'),
    ('approved', 'Permission / Approved', 5, FALSE, 'Approved for execution or statutory permission granted'),
    ('resource_allocation', 'Funding & Resource Allocation', 6, FALSE, 'Securing funds, skills, partners and equipment'),
    ('ready', 'Ready to Start', 7, FALSE, 'Requirements met and team mobilised'),
    ('in_progress', 'In Progress', 8, FALSE, 'Active execution underway'),
    ('completed', 'Completed', 9, FALSE, 'Planned deliverables finished; awaiting verification'),
    ('outcome_verification', 'Outcome Verification', 10, FALSE, 'Independent or institutional verification of evidence and outcomes'),
    ('closed', 'Closed / Maintained', 11, TRUE, 'Verified and transitioned to long-term maintenance or archive'),
    ('cancelled', 'Cancelled', 99, TRUE, 'Withdrawn or cancelled before completion')
ON CONFLICT (code) DO NOTHING;

INSERT INTO missions.mission_status_transitions (from_status, to_status, workflow_complexity, requires_approval) VALUES
    ('draft', 'submitted', 'lightweight', FALSE),
    ('submitted', 'in_progress', 'lightweight', FALSE),
    ('in_progress', 'completed', 'lightweight', FALSE),
    ('completed', 'closed', 'lightweight', FALSE),
    ('draft', 'submitted', 'standard', FALSE),
    ('submitted', 'community_validation', 'standard', FALSE),
    ('community_validation', 'approved', 'standard', TRUE),
    ('approved', 'resource_allocation', 'standard', FALSE),
    ('resource_allocation', 'ready', 'standard', FALSE),
    ('ready', 'in_progress', 'standard', FALSE),
    ('in_progress', 'completed', 'standard', FALSE),
    ('completed', 'outcome_verification', 'standard', FALSE),
    ('outcome_verification', 'closed', 'standard', TRUE),
    ('draft', 'submitted', 'formal_public', FALSE),
    ('submitted', 'community_validation', 'formal_public', FALSE),
    ('community_validation', 'feasibility_review', 'formal_public', TRUE),
    ('feasibility_review', 'approved', 'formal_public', TRUE),
    ('approved', 'resource_allocation', 'formal_public', FALSE),
    ('resource_allocation', 'ready', 'formal_public', FALSE),
    ('ready', 'in_progress', 'formal_public', FALSE),
    ('in_progress', 'completed', 'formal_public', FALSE),
    ('completed', 'outcome_verification', 'formal_public', FALSE),
    ('outcome_verification', 'closed', 'formal_public', TRUE)
ON CONFLICT DO NOTHING;

INSERT INTO missions.requirement_types (code, name, description) VALUES
    ('skill', 'Skill / Human Talent', 'Students, engineers, trainers or skilled volunteers'),
    ('funding', 'Funding / Budget', 'Grants, CSR funds, donations or sponsorships'),
    ('equipment', 'Equipment & Materials', 'Solar panels, computers, farm machinery or construction material'),
    ('expertise', 'Domain Expertise', 'Agriculture, health, civic or legal specialists'),
    ('permission', 'Statutory Permission / Review', 'Panchayat, municipal or departmental review/approval'),
    ('partner', 'Institutional Partner', 'Local NGO, college, FPO or logistics partner')
ON CONFLICT (code) DO NOTHING;

-- 10. Partnership Types, Farming Practices, Waste Types, Verification & Consent Types
INSERT INTO partnerships.partnership_types (code, name) VALUES
    ('ngo', 'NGO Partnership'),
    ('trust', 'Trust Partnership'),
    ('corporate', 'Corporate Partnership'),
    ('csr', 'CSR Partnership'),
    ('university', 'University & Academic Partnership'),
    ('government', 'Government Institutional Partnership'),
    ('fpo', 'FPO Partnership'),
    ('technology', 'Technology Partnership'),
    ('media', 'Media Partnership'),
    ('research', 'Research Partnership')
ON CONFLICT (code) DO NOTHING;

INSERT INTO domains.farming_practices (code, name, practice_type) VALUES
    ('certified_organic', 'Certified Organic Farming', 'organic'),
    ('natural_farming', 'Natural / Zero-Budget Natural Farming', 'zbnf'),
    ('agroforestry_silvipasture', 'Agroforestry & Silvipasture', 'agroforestry'),
    ('regenerative_soil', 'Regenerative Soil & Mulching', 'regenerative')
ON CONFLICT (code) DO NOTHING;

INSERT INTO domains.waste_material_types (code, name, category, is_recyclable) VALUES
    ('pet_plastic', 'PET & Clean Plastic', 'plastic', TRUE),
    ('organic_compostable', 'Organic / Wet Waste', 'organic', TRUE),
    ('ewaste', 'Electronic Waste', 'ewaste', TRUE),
    ('metal_scrap', 'Metal Scrap', 'metal', TRUE),
    ('glass', 'Glass', 'glass', TRUE),
    ('paper_cardboard', 'Paper & Cardboard', 'paper', TRUE)
ON CONFLICT (code) DO NOTHING;

INSERT INTO trust.verification_types (code, target_kind, name, validity_days) VALUES
    ('person_kyc', 'person', 'Individual Identity Verification', 1095),
    ('ngo_registration', 'organisation', 'NGO / Trust Registration Verification', 365),
    ('fpo_registration', 'organisation', 'FPO Registration Verification', 365),
    ('csr_eligibility', 'organisation', 'CSR-1 & Eligibility Verification', 365),
    ('education_institution', 'organisation', 'Educational Institution Verification', 730),
    ('health_practitioner', 'person', 'Qualified Health Practitioner Credential Check', 365),
    ('mission_outcome', 'mission', 'Independent Mission Outcome Verification', NULL)
ON CONFLICT (code) DO NOTHING;

INSERT INTO trust.consent_types (code, name, purpose_description, is_revocable, version) VALUES
    ('platform_profile_processing', 'Profile & Matching Consent', 'Consent to process profile skills and availability for mission matching.', TRUE, '1.0'),
    ('media_story_publication', 'Media & Story Publication Consent', 'Consent for publishing photographs, video or stories on LokSangam Lok.', TRUE, '1.0'),
    ('minor_media_guardian', 'Minor Media Guardian Consent', 'Explicit parent/guardian consent for featuring a minor in media.', TRUE, '1.0'),
    ('traditional_knowledge_stewardship', 'Community Knowledge Governance Consent', 'Community-authorised consent defining access and attribution for traditional knowledge.', TRUE, '1.0'),
    ('health_referral_coordination', 'Health Referral Coordination Consent', 'Consent to share limited contact/referral coordination info with an authorised health provider.', TRUE, '1.0')
ON CONFLICT (code) DO NOTHING;

-- 11. Impact Indicator Categories & Core Indicators (Section 16.3)
INSERT INTO intelligence.indicator_categories (code, name) VALUES
    ('economic', 'Economic & Livelihoods'),
    ('social', 'Social & Community'),
    ('education', 'Education & Skilling'),
    ('environment', 'Environment & Climate'),
    ('civic', 'Civic & Public Infrastructure'),
    ('health', 'Health & Wellbeing')
ON CONFLICT (code) DO NOTHING;

INSERT INTO intelligence.impact_indicators (category_id, code, name, unit, collection_method, reporting_period)
SELECT c.id, i.code, i.name, i.unit, i.method, i.period
FROM (VALUES
    ('economic', 'farmers_connected', 'Farmers Connected', 'farmers', 'FPO & farmer profile linkage', 'monthly'),
    ('education', 'students_trained', 'Students Trained', 'students', 'Verified training & project completions', 'monthly'),
    ('economic', 'enterprises_digitised', 'Enterprises Digitised', 'enterprises', 'Completed digitisation projects', 'quarterly'),
    ('economic', 'jobs_supported', 'Jobs Created or Supported', 'jobs', 'Verified enterprise employment records', 'quarterly'),
    ('economic', 'produce_sold_kg', 'Agricultural Produce Sold via Platform', 'kg', 'Confirmed agri_orders settlement records', 'monthly'),
    ('civic', 'public_assets_restored', 'Public Assets Restored', 'assets', 'Verified civic and waterbody restoration outcomes', 'quarterly'),
    ('environment', 'waste_diverted_kg', 'Waste Diverted from Disposal', 'kg', 'Verified waste_collection_records', 'monthly'),
    ('social', 'missions_completed', 'Community Missions Completed', 'missions', 'Verified closed missions count', 'monthly')
) AS i(cat_code, code, name, unit, method, period)
JOIN intelligence.indicator_categories c ON c.code = i.cat_code
ON CONFLICT (code) DO NOTHING;

-- 12. Foundational Geography & Root Scope Node (India -> Madhya Pradesh -> Indore / Mandla)
INSERT INTO geography.administrative_units (id, unit_type, country_code, lgd_code, name, local_name, hierarchy_path, is_urban)
VALUES
    ('01900000-0000-7000-8000-000000000001', 'country', 'IN', 'IN', 'India', 'भारत', 'in', FALSE)
ON CONFLICT (unit_type, lgd_code) DO NOTHING;

INSERT INTO geography.administrative_units (id, unit_type, parent_unit_id, country_code, lgd_code, name, local_name, hierarchy_path, is_urban)
VALUES
    ('01900000-0000-7000-8000-000000000023', 'state', '01900000-0000-7000-8000-000000000001', 'IN', '23', 'Madhya Pradesh', 'मध्य प्रदेश', 'in.mp', FALSE)
ON CONFLICT (unit_type, lgd_code) DO NOTHING;

INSERT INTO geography.states (administrative_unit_id, state_code, iso_3166_2, is_union_territory, capital_name)
VALUES ('01900000-0000-7000-8000-000000000023', 'MP', 'IN-MP', FALSE, 'Bhopal')
ON CONFLICT (administrative_unit_id) DO NOTHING;

INSERT INTO geography.administrative_units (id, unit_type, parent_unit_id, country_code, lgd_code, name, local_name, hierarchy_path, is_urban)
VALUES
    ('01900000-0000-7000-8000-000000000406', 'district', '01900000-0000-7000-8000-000000000023', 'IN', '406', 'Indore', 'इंदौर', 'in.mp.indore', FALSE),
    ('01900000-0000-7000-8000-000000000414', 'district', '01900000-0000-7000-8000-000000000023', 'IN', '414', 'Mandla', 'मंडला', 'in.mp.mandla', FALSE)
ON CONFLICT (unit_type, lgd_code) DO NOTHING;

INSERT INTO geography.districts (administrative_unit_id, state_unit_id, lgd_district_code, rto_code, headquarters_name)
VALUES
    ('01900000-0000-7000-8000-000000000406', '01900000-0000-7000-8000-000000000023', '406', 'MP-09', 'Indore'),
    ('01900000-0000-7000-8000-000000000414', '01900000-0000-7000-8000-000000000023', '414', 'MP-51', 'Mandla')
ON CONFLICT (administrative_unit_id) DO NOTHING;

-- Platform Root & Regional Scope Nodes
INSERT INTO access.scope_nodes (id, scope_type, resource_id, parent_scope_id, label)
VALUES
    ('01900000-0000-7000-8000-100000000001', 'platform', '00000000-0000-0000-0000-000000000000', NULL, 'LokSangam Platform'),
    ('01900000-0000-7000-8000-100000000023', 'state', '01900000-0000-7000-8000-000000000023', '01900000-0000-7000-8000-100000000001', 'Madhya Pradesh'),
    ('01900000-0000-7000-8000-100000000406', 'district', '01900000-0000-7000-8000-000000000406', '01900000-0000-7000-8000-100000000023', 'Indore District'),
    ('01900000-0000-7000-8000-100000000414', 'district', '01900000-0000-7000-8000-000000000414', '01900000-0000-7000-8000-100000000023', 'Mandla District')
ON CONFLICT (scope_type, resource_id) DO NOTHING;

-- Populate scope_hierarchy closure for initial root scopes
INSERT INTO access.scope_hierarchy (ancestor_scope_id, descendant_scope_id, depth) VALUES
    ('01900000-0000-7000-8000-100000000001', '01900000-0000-7000-8000-100000000001', 0),
    ('01900000-0000-7000-8000-100000000023', '01900000-0000-7000-8000-100000000023', 0),
    ('01900000-0000-7000-8000-100000000406', '01900000-0000-7000-8000-100000000406', 0),
    ('01900000-0000-7000-8000-100000000414', '01900000-0000-7000-8000-100000000414', 0),
    ('01900000-0000-7000-8000-100000000001', '01900000-0000-7000-8000-100000000023', 1),
    ('01900000-0000-7000-8000-100000000001', '01900000-0000-7000-8000-100000000406', 2),
    ('01900000-0000-7000-8000-100000000001', '01900000-0000-7000-8000-100000000414', 2),
    ('01900000-0000-7000-8000-100000000023', '01900000-0000-7000-8000-100000000406', 1),
    ('01900000-0000-7000-8000-100000000023', '01900000-0000-7000-8000-100000000414', 1)
ON CONFLICT DO NOTHING;
