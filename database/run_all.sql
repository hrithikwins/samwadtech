-- ============================================================================
-- LokSangam OS - Master Database Deployment Runner
-- Execute inside target database `samwadtechdb`:
--   psql -U postgres -d samwadtechdb -f database/run_all.sql
-- ============================================================================

\set ON_ERROR_STOP on
\timing on

\echo '==> [00] Extensions, 15 schemas, UUIDv7 & helper functions...'
\ir schema/00_extensions_and_schemas.sql

\echo '==> [01] Platform core (languages, settings, entity registry, outbox, files)...'
\ir schema/01_platform_core.sql

\echo '==> [02] Identity schema...'
\ir schema/02_identity.sql

\echo '==> [03] Access schema (RBAC, scopes, delegations, SoD)...'
\ir schema/03_access.sql

\echo '==> [04] Geography schema...'
\ir schema/04_geography.sql

\echo '==> [05] Organisations schema (core + 8 extensions)...'
\ir schema/05_organisations.sql

\echo '==> [06] Communities schema...'
\ir schema/06_communities.sql

\echo '==> [07] Missions schema (collaboration engine)...'
\ir schema/07_missions.sql

\echo '==> [08] Domains schema (Agriculture, Civic, Environment, Health)...'
\ir schema/08_domains.sql

\echo '==> [09] Education schema (Network + Rural Development Credits)...'
\ir schema/09_education.sql

\echo '==> [10] Enterprise schema (MSMEs, Artisans, Solar IT Labs)...'
\ir schema/10_enterprise.sql

\echo '==> [11] Media schema (LokSangam Lok, Creators, Ambassadors, Consent)...'
\ir schema/11_media.sql

\echo '==> [12] Partnerships schema (Multi-party, MoUs, CSR)...'
\ir schema/12_partnerships.sql

\echo '==> [13] Finance schema (Funding, Budgets, Payments, Double-Entry Ledger)...'
\ir schema/13_finance.sql

\echo '==> [14] Trust schema (Verification, Consent, Audit, Knowledge Governance)...'
\ir schema/14_trust.sql

\echo '==> [15] Intelligence schema (AI Jobs, Matching, Impact Analytics)...'
\ir schema/15_intelligence.sql

\echo '==> [16] Platform services (Events, Groups, Messaging, Notifications, Workflows, Forms)...'
\ir schema/16_platform_services.sql

\echo '==> [17] Cross-schema deferred foreign keys & discovery indexes...'
\ir schema/17_cross_schema_fks_and_indexes.sql

\echo '==> [18] Automated triggers & RLS context helpers...'
\ir schema/18_triggers_and_rls_helpers.sql

\echo '==> [19] Seeding foundational catalogues & Madhya Pradesh root scopes...'
\ir seed/19_seed_catalogues.sql

\echo '==> LokSangam OS database setup completed successfully!'
