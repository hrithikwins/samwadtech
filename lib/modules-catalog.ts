export interface ModuleInfo {
  schema: string;
  href: string;
  title: string;
  titleHi: string;
  folio: string;
  description: string;
  icon: string;
  featuredTables: string[];
}

export const MODULES_CATALOG: ModuleInfo[] = [
  { schema: "platform", href: "/admin/modules/platform", title: "Platform Core", titleHi: "मंच मूल", folio: "01", description: "Languages, system settings, events, groups, messaging, workflows, and forms.", icon: "Layers", featuredTables: ["languages", "system_settings", "events", "groups", "announcements"] },
  { schema: "identity", href: "/admin/auth", title: "Unified Identity", titleHi: "एकीकृत पहचान", folio: "02", description: "Users, person profiles, skills, qualifications, languages, and sessions.", icon: "Users", featuredTables: ["users", "person_profiles", "skills", "user_skills", "user_languages"] },
  { schema: "access", href: "/admin/roles", title: "Access & Roles", titleHi: "पहुँच और भूमिकाएँ", folio: "03", description: "Hierarchical RBAC, 10 role families, 79 roles, permissions, and scope rules.", icon: "ShieldCheck", featuredTables: ["role_families", "roles", "permissions", "user_role_assignments", "access_scopes"] },
  { schema: "geography", href: "/admin/geography", title: "Civic & Regional Geography", titleHi: "भौगोलिक मानचित्र", folio: "04", description: "States, divisions, districts, blocks, gram panchayats, villages, and wards.", icon: "MapPin", featuredTables: ["states", "divisions", "districts", "blocks", "villages"] },
  { schema: "organisations", href: "/admin/organisations", title: "Organisations", titleHi: "संस्थाएँ", folio: "05", description: "NGOs, FPOs, MSMEs, CSR arms, trusts, educational and public institutions.", icon: "Building2", featuredTables: ["organisations", "organisation_types", "ngo_profiles", "fpo_profiles", "organisation_memberships"] },
  { schema: "communities", href: "/admin/organisations", title: "Communities", titleHi: "समुदाय", folio: "06", description: "Local communities, memberships, circles, and community-organisation links.", icon: "HeartHandshake", featuredTables: ["communities", "community_types", "community_memberships", "community_organisations"] },
  { schema: "missions", href: "/admin/missions", title: "Mission Engine", titleHi: "मिशन तंत्र", folio: "07", description: "Shared collaboration engine for missions, milestones, tasks, and evidence.", icon: "Compass", featuredTables: ["missions", "mission_types", "mission_statuses", "mission_tasks", "mission_milestones"] },
  { schema: "domains", href: "/admin/domains", title: "Sector Domains", titleHi: "क्षेत्रीय प्रभाग", folio: "08", description: "Agriculture, civic governance, environment, waterbodies, and public health.", icon: "Sprout", featuredTables: ["agriculture_programmes", "civic_service_requests", "environment_projects", "waterbodies", "health_programmes"] },
  { schema: "education", href: "/admin/education", title: "Education & Credits", titleHi: "शिक्षा एवं श्रेय", folio: "09", description: "Institutions, students, faculty, internships, and Rural Development Credits.", icon: "GraduationCap", featuredTables: ["institution_details", "student_profiles", "student_projects", "internships", "rural_credit_projects"] },
  { schema: "enterprise", href: "/admin/enterprise", title: "Enterprise & MSME", titleHi: "उद्यम एवं शिल्प", folio: "10", description: "MSMEs, rural artisans, products, services, orders, and solar IT labs.", icon: "Store", featuredTables: ["enterprise_profiles", "business_products", "business_services", "business_orders", "business_facilities"] },
  { schema: "media", href: "/admin/media", title: "SamwadTech Media", titleHi: "संवादटेक मीडिया", folio: "11", description: "Creators, regional ambassadors, storytelling campaigns, and media consent.", icon: "Video", featuredTables: ["stories", "campaigns", "creator_profiles", "ambassador_profiles", "media_releases"] },
  { schema: "partnerships", href: "/admin/governance", title: "Partnerships & CSR", titleHi: "साझेदारी एवं सीएसआर", folio: "12", description: "Multi-party partnerships, MoUs, institutional programmes, and CSR allocations.", icon: "Handshake", featuredTables: ["partnerships", "partnership_agreements", "csr_programmes", "csr_allocations", "institutional_programmes"] },
  { schema: "finance", href: "/admin/governance", title: "Finance & Ledger", titleHi: "वित्त एवं बहीखाता", folio: "13", description: "Funding programmes, mission budgets, disbursements, and double-entry ledger.", icon: "Landmark", featuredTables: ["funding_programmes", "mission_budgets", "contributions", "expenses", "ledger_entries"] },
  { schema: "trust", href: "/admin/governance", title: "Trust & Governance", titleHi: "विश्वास एवं लेखापरीक्षा", folio: "14", description: "Verifications, consent records, immutable audit logs, and knowledge governance.", icon: "Scale", featuredTables: ["verification_requests", "consent_records", "knowledge_records", "audit_logs", "approval_workflows"] },
  { schema: "intelligence", href: "/admin/governance", title: "Intelligence & Impact", titleHi: "बुद्धिमत्ता एवं प्रभाव", folio: "15", description: "AI jobs, matching engine, impact indicators, targets, and district snapshots.", icon: "Sparkles", featuredTables: ["impact_indicators", "impact_measurements", "ai_jobs", "matching_requests", "district_impact_snapshots"] },
];

export function getModuleBySchema(schema: string): ModuleInfo | undefined {
  return MODULES_CATALOG.find((m) => m.schema === schema);
}
