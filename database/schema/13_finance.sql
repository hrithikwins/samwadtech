-- ============================================================================
-- LokSangam OS - 13: Finance Schema (Budgets, Funding, Payments & Double-Entry Ledger)
-- Section 14: Preserves explicit distinction between pledge, allocation,
-- initiated payment, settled payment, disbursement and accounting entries.
-- ============================================================================

-- 1. Funding Sources (Section 14.2)
CREATE TABLE finance.funding_sources (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    source_type VARCHAR(40) NOT NULL
        CHECK (source_type IN ('csr', 'grant', 'donation', 'sponsorship', 'institutional_budget', 'government_scheme', 'self_funded')),
    organisation_id UUID REFERENCES organisations.organisations(id),
    user_id UUID REFERENCES identity.users(id),
    name VARCHAR(200) NOT NULL,
    description TEXT,
    regulatory_compliance_status VARCHAR(40) NOT NULL DEFAULT 'pending_verification'
        CHECK (regulatory_compliance_status IN ('pending_verification', 'verified', 'exempt', 'restricted')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Funding Programmes (Section 14.2)
CREATE TABLE finance.funding_programmes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    funding_source_id UUID NOT NULL REFERENCES finance.funding_sources(id),
    csr_programme_id UUID REFERENCES partnerships.csr_programmes(id),
    title VARCHAR(220) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    total_corpus NUMERIC(18,2) CHECK (total_corpus >= 0),
    start_date DATE,
    end_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('draft', 'active', 'exhausted', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Funding Commitments (Section 14.2)
CREATE TABLE finance.funding_commitments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    funding_programme_id UUID REFERENCES finance.funding_programmes(id),
    funding_source_id UUID NOT NULL REFERENCES finance.funding_sources(id),
    committed_by_organisation_id UUID REFERENCES organisations.organisations(id),
    committed_by_user_id UUID REFERENCES identity.users(id),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    committed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    valid_until DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'pledged'
        CHECK (status IN ('pledged', 'documented', 'active', 'fulfilled', 'cancelled', 'expired')),
    notes TEXT
);

-- 4. Funding Allocations to Programmes or Missions (Section 14.2)
CREATE TABLE finance.funding_allocations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    commitment_id UUID REFERENCES finance.funding_commitments(id),
    funding_programme_id UUID REFERENCES finance.funding_programmes(id),
    mission_id UUID NOT NULL REFERENCES missions.missions(id),
    recipient_organisation_id UUID REFERENCES organisations.organisations(id),
    allocated_amount NUMERIC(18,2) NOT NULL CHECK (allocated_amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    approved_by UUID REFERENCES identity.users(id),
    approved_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL DEFAULT 'proposed'
        CHECK (status IN ('proposed', 'approved', 'partially_disbursed', 'fully_disbursed', 'reallocated', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_finance_allocations_mission ON finance.funding_allocations (mission_id, status);

-- 5. Mission Budgets (Section 14.2)
CREATE TABLE finance.mission_budgets (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    version_no INTEGER NOT NULL DEFAULT 1,
    total_budget_amount NUMERIC(18,2) NOT NULL CHECK (total_budget_amount >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    status VARCHAR(30) NOT NULL DEFAULT 'draft'
        CHECK (status IN ('draft', 'submitted', 'approved', 'superseded', 'rejected')),
    approved_by UUID REFERENCES identity.users(id),
    approved_at TIMESTAMPTZ,
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (mission_id, version_no)
);

-- 6. Budget Line Items (Section 14.2)
CREATE TABLE finance.budget_line_items (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_budget_id UUID NOT NULL REFERENCES finance.mission_budgets(id) ON DELETE CASCADE,
    category VARCHAR(80) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    budgeted_amount NUMERIC(18,2) NOT NULL CHECK (budgeted_amount >= 0),
    spent_amount NUMERIC(18,2) NOT NULL DEFAULT 0 CHECK (spent_amount >= 0)
);

-- 7. Contributions (Money or in-kind — explicit financial states, Sec 14.2)
CREATE TABLE finance.contributions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID REFERENCES missions.missions(id),
    funding_allocation_id UUID REFERENCES finance.funding_allocations(id),
    contributor_user_id UUID REFERENCES identity.users(id),
    contributor_organisation_id UUID REFERENCES organisations.organisations(id),
    contribution_mode VARCHAR(20) NOT NULL CHECK (contribution_mode IN ('monetary', 'in_kind')),
    amount NUMERIC(18,2) CHECK (amount >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    in_kind_description TEXT,
    financial_state VARCHAR(30) NOT NULL DEFAULT 'pledged'
        CHECK (financial_state IN ('pledged', 'approved_allocation', 'payment_initiated', 'settled', 'delivered', 'failed', 'cancelled', 'refunded')),
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (contributor_user_id IS NOT NULL OR contributor_organisation_id IS NOT NULL)
);

CREATE INDEX idx_finance_contributions_mission ON finance.contributions (mission_id, recorded_at);

-- 8. Payment Orders (Section 14.2)
CREATE TABLE finance.payment_orders (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    order_reference VARCHAR(80) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-PAY'),
    contribution_id UUID REFERENCES finance.contributions(id),
    mission_id UUID REFERENCES missions.missions(id),
    payer_user_id UUID REFERENCES identity.users(id),
    payer_organisation_id UUID REFERENCES organisations.organisations(id),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    purpose VARCHAR(150),
    status VARCHAR(30) NOT NULL DEFAULT 'created'
        CHECK (status IN ('created', 'initiated', 'authorized', 'settled', 'failed', 'expired', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Payment Transactions (Provider references — Section 14.2)
CREATE TABLE finance.payment_transactions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    payment_order_id UUID NOT NULL REFERENCES finance.payment_orders(id),
    mission_id UUID REFERENCES missions.missions(id),
    provider_name VARCHAR(60) NOT NULL,
    provider_transaction_ref VARCHAR(160) NOT NULL,
    payment_method VARCHAR(50),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    status VARCHAR(30) NOT NULL DEFAULT 'initiated'
        CHECK (status IN ('initiated', 'pending', 'captured', 'settled', 'failed', 'reversed')),
    settled_at TIMESTAMPTZ,
    provider_metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (provider_name, provider_transaction_ref)
);

CREATE INDEX idx_finance_tx_mission_time ON finance.payment_transactions (mission_id, created_at);

-- 10. Disbursements (Fund releases — Section 14.2)
CREATE TABLE finance.disbursements (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    funding_allocation_id UUID REFERENCES finance.funding_allocations(id),
    mission_id UUID NOT NULL REFERENCES missions.missions(id),
    recipient_organisation_id UUID REFERENCES organisations.organisations(id),
    recipient_user_id UUID REFERENCES identity.users(id),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    payment_reference VARCHAR(150),
    approved_by UUID REFERENCES identity.users(id),
    disbursed_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL DEFAULT 'pending_approval'
        CHECK (status IN ('pending_approval', 'approved', 'initiated', 'settled', 'failed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (recipient_organisation_id IS NOT NULL OR recipient_user_id IS NOT NULL)
);

-- 11. Expense Categories (Section 14.2)
CREATE TABLE finance.expense_categories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_category_id UUID REFERENCES finance.expense_categories(id),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT
);

-- 12. Expenses (Section 14.2)
CREATE TABLE finance.expenses (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id),
    budget_line_item_id UUID REFERENCES finance.budget_line_items(id),
    expense_category_id UUID REFERENCES finance.expense_categories(id),
    incurred_by_user_id UUID NOT NULL REFERENCES identity.users(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    expense_date DATE NOT NULL DEFAULT CURRENT_DATE,
    description TEXT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('draft', 'submitted', 'verified', 'approved', 'reimbursed', 'rejected')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 13. Supporting Receipts (Section 14.2)
CREATE TABLE finance.receipts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    expense_id UUID REFERENCES finance.expenses(id),
    contribution_id UUID REFERENCES finance.contributions(id),
    disbursement_id UUID REFERENCES finance.disbursements(id),
    receipt_number VARCHAR(100) UNIQUE NOT NULL,
    file_id UUID REFERENCES platform.files(id),
    amount NUMERIC(18,2) NOT NULL CHECK (amount >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (expense_id IS NOT NULL OR contribution_id IS NOT NULL OR disbursement_id IS NOT NULL)
);

-- 14. Refunds (Section 14.2)
CREATE TABLE finance.refunds (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    payment_transaction_id UUID NOT NULL REFERENCES finance.payment_transactions(id),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    reason TEXT NOT NULL,
    provider_refund_ref VARCHAR(160),
    status VARCHAR(30) NOT NULL DEFAULT 'requested'
        CHECK (status IN ('requested', 'approved', 'initiated', 'settled', 'failed', 'rejected')),
    refunded_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 15. Financial Approvals (Enforces Separation of Duty — Sec 14.2 & 4.5)
CREATE TABLE finance.financial_approvals (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    entity_type VARCHAR(40) NOT NULL
        CHECK (entity_type IN ('mission_budget', 'funding_allocation', 'disbursement', 'expense', 'refund')),
    entity_id UUID NOT NULL,
    requested_by UUID NOT NULL REFERENCES identity.users(id),
    approver_user_id UUID REFERENCES identity.users(id),
    decision VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (decision IN ('pending', 'approved', 'rejected', 'returned')),
    comments TEXT,
    decided_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (approver_user_id IS NULL OR approver_user_id <> requested_by)
);

-- 16. Double-Entry Ledger Accounts (Section 14.2)
CREATE TABLE finance.ledger_accounts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    account_code VARCHAR(50) UNIQUE NOT NULL,
    account_name VARCHAR(180) NOT NULL,
    account_type VARCHAR(30) NOT NULL
        CHECK (account_type IN ('asset', 'liability', 'equity', 'income', 'expense')),
    organisation_id UUID REFERENCES organisations.organisations(id),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 17. Append-Only Double-Entry Ledger Entries (Section 14.2 & 21.6)
CREATE TABLE finance.ledger_entries (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    transaction_group_id UUID NOT NULL,
    ledger_account_id UUID NOT NULL REFERENCES finance.ledger_accounts(id),
    mission_id UUID REFERENCES missions.missions(id),
    entry_side VARCHAR(10) NOT NULL CHECK (entry_side IN ('debit', 'credit')),
    amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    reference_type VARCHAR(50) NOT NULL,
    reference_id UUID NOT NULL,
    description TEXT,
    posted_by UUID REFERENCES identity.users(id),
    posted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_finance_ledger_group ON finance.ledger_entries (transaction_group_id);
CREATE INDEX idx_finance_ledger_account_time ON finance.ledger_entries (ledger_account_id, posted_at);
