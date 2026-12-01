-- ============================================================================
-- LokSangam OS - 09: Education Schema (Kaushal & Rural Development Credits)
-- Section 10: Schools, colleges, students, faculty, mentors, internships, credits.
-- ============================================================================

-- 1. Institution Details (1:1 extension on organisations — Section 10.2)
CREATE TABLE education.institution_details (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    institution_type VARCHAR(50) NOT NULL
        CHECK (institution_type IN ('school', 'college', 'university', 'iti', 'polytechnic', 'research_centre', 'skill_institute')),
    aishe_or_udise_code VARCHAR(50),
    campus_unit_id UUID REFERENCES geography.administrative_units(id),
    accreditation_summary TEXT,
    has_rural_credit_cell BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Academic Departments (Section 10.2)
CREATE TABLE education.academic_departments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    institution_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    name VARCHAR(180) NOT NULL,
    code VARCHAR(40),
    hod_user_id UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (institution_organisation_id, name)
);

-- 3. Academic Programmes (Section 10.2)
CREATE TABLE education.academic_programmes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    institution_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    department_id UUID REFERENCES education.academic_departments(id),
    programme_name VARCHAR(200) NOT NULL,
    code VARCHAR(50),
    degree_level VARCHAR(50) NOT NULL
        CHECK (degree_level IN ('school', 'certificate', 'diploma', 'iti', 'undergraduate', 'postgraduate', 'doctoral', 'fellowship')),
    duration_years NUMERIC(3,1),
    total_credits NUMERIC(6,2),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Academic Batches (Section 10.2)
CREATE TABLE education.academic_batches (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    programme_id UUID NOT NULL REFERENCES education.academic_programmes(id) ON DELETE CASCADE,
    batch_label VARCHAR(80) NOT NULL,
    start_year SMALLINT NOT NULL,
    end_year SMALLINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (programme_id, batch_label)
);

-- 5. Student Profiles (Section 10.2)
CREATE TABLE education.student_profiles (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    enrolment_number VARCHAR(80),
    current_institution_id UUID REFERENCES organisations.organisations(id),
    current_programme_id UUID REFERENCES education.academic_programmes(id),
    current_semester SMALLINT,
    graduation_year SMALLINT,
    career_interests TEXT[],
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Faculty Profiles (Section 10.2)
CREATE TABLE education.faculty_profiles (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    institution_organisation_id UUID REFERENCES organisations.organisations(id),
    department_id UUID REFERENCES education.academic_departments(id),
    designation VARCHAR(120),
    specialisation VARCHAR(180),
    is_rural_credit_coordinator BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Mentor Profiles (Section 10.2)
CREATE TABLE education.mentor_profiles (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    organisation_id UUID REFERENCES organisations.organisations(id),
    expertise_areas TEXT[],
    mentoring_capacity INTEGER DEFAULT 5,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Student Enrolments (M:N over time — Section 10.2 & 20)
CREATE TABLE education.student_enrolments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    institution_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    programme_id UUID REFERENCES education.academic_programmes(id),
    batch_id UUID REFERENCES education.academic_batches(id),
    roll_number VARCHAR(80),
    enrolment_status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (enrolment_status IN ('applied', 'active', 'on_leave', 'graduated', 'withdrawn')),
    enrolled_on DATE,
    completed_on DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_edu_enrolments_student ON education.student_enrolments (student_user_id, enrolment_status);

-- 9. Student Projects (linked to Missions — Section 10.2)
CREATE TABLE education.student_projects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID REFERENCES missions.missions(id),
    institution_organisation_id UUID REFERENCES organisations.organisations(id),
    title VARCHAR(240) NOT NULL,
    abstract TEXT,
    project_type VARCHAR(50) NOT NULL DEFAULT 'fieldwork'
        CHECK (project_type IN ('fieldwork', 'capstone', 'research', 'innovation', 'internship_project', 'community_service')),
    status VARCHAR(30) NOT NULL DEFAULT 'proposed'
        CHECK (status IN ('proposed', 'approved', 'in_progress', 'submitted', 'evaluated', 'completed')),
    started_on DATE,
    completed_on DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE education.student_project_members (
    project_id UUID NOT NULL REFERENCES education.student_projects(id) ON DELETE CASCADE,
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    member_role VARCHAR(60) DEFAULT 'member',
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (project_id, student_user_id)
);

-- 10. Project Supervisors (Section 10.2)
CREATE TABLE education.project_supervisors (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    project_id UUID NOT NULL REFERENCES education.student_projects(id) ON DELETE CASCADE,
    supervisor_user_id UUID NOT NULL REFERENCES identity.users(id),
    supervisor_type VARCHAR(40) NOT NULL
        CHECK (supervisor_type IN ('faculty_mentor', 'external_mentor', 'field_supervisor', 'community_guide')),
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (project_id, supervisor_user_id, supervisor_type)
);

-- 11. Project Evaluations (Section 10.2)
CREATE TABLE education.project_evaluations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    project_id UUID NOT NULL REFERENCES education.student_projects(id) ON DELETE CASCADE,
    evaluator_user_id UUID NOT NULL REFERENCES identity.users(id),
    score NUMERIC(6,2),
    max_score NUMERIC(6,2),
    grade VARCHAR(20),
    remarks TEXT,
    evaluated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. Internships (Section 10.2)
CREATE TABLE education.internships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    host_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    mission_id UUID REFERENCES missions.missions(id),
    title VARCHAR(220) NOT NULL,
    description TEXT,
    domain VARCHAR(80),
    stipend_inr NUMERIC(12,2),
    duration_weeks INTEGER,
    positions_count INTEGER DEFAULT 1,
    location_unit_id UUID REFERENCES geography.administrative_units(id),
    is_remote BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('draft', 'open', 'closed', 'filled', 'cancelled')),
    application_deadline DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 13. Internship Applications (Section 10.2)
CREATE TABLE education.internship_applications (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    internship_id UUID NOT NULL REFERENCES education.internships(id) ON DELETE CASCADE,
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    cover_note TEXT,
    resume_file_id UUID REFERENCES platform.files(id),
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'shortlisted', 'interviewing', 'offered', 'accepted', 'rejected', 'withdrawn')),
    applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    reviewed_at TIMESTAMPTZ,

    UNIQUE (internship_id, student_user_id)
);

-- 14. Scholarships (Section 10.2)
CREATE TABLE education.scholarships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    sponsor_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    title VARCHAR(220) NOT NULL,
    eligibility_criteria TEXT,
    amount_inr NUMERIC(14,2) NOT NULL CHECK (amount_inr >= 0),
    slots_count INTEGER,
    application_deadline DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('draft', 'open', 'closed', 'awarded')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 15. Scholarship Applications (Section 10.2)
CREATE TABLE education.scholarship_applications (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    scholarship_id UUID NOT NULL REFERENCES education.scholarships(id) ON DELETE CASCADE,
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    statement TEXT,
    supporting_file_id UUID REFERENCES platform.files(id),
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'under_review', 'approved', 'disbursed', 'rejected', 'withdrawn')),
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    decided_at TIMESTAMPTZ,

    UNIQUE (scholarship_id, student_user_id)
);

-- 16. Training Programmes (Section 10.2)
CREATE TABLE education.training_programmes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    provider_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    mission_id UUID REFERENCES missions.missions(id),
    title VARCHAR(220) NOT NULL,
    skill_id UUID REFERENCES identity.skills(id),
    delivery_mode VARCHAR(30) NOT NULL DEFAULT 'in_person'
        CHECK (delivery_mode IN ('in_person', 'online', 'hybrid')),
    duration_hours NUMERIC(7,1),
    certification_offered BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 17. Training Enrolments (Section 10.2)
CREATE TABLE education.training_enrolments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    training_programme_id UUID NOT NULL REFERENCES education.training_programmes(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    status VARCHAR(30) NOT NULL DEFAULT 'enrolled'
        CHECK (status IN ('enrolled', 'in_progress', 'completed', 'dropped')),
    enrolled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    score NUMERIC(6,2),

    UNIQUE (training_programme_id, user_id)
);

-- 18. Student Certificates (Section 10.2)
CREATE TABLE education.student_certificates (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    issuing_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    training_programme_id UUID REFERENCES education.training_programmes(id),
    project_id UUID REFERENCES education.student_projects(id),
    certificate_number VARCHAR(100) UNIQUE NOT NULL,
    title VARCHAR(220) NOT NULL,
    issued_on DATE NOT NULL DEFAULT CURRENT_DATE,
    file_id UUID REFERENCES platform.files(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 19. Academic Credit Frameworks (Section 10.2)
CREATE TABLE education.credit_frameworks (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    institution_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    framework_name VARCHAR(180) NOT NULL,
    hours_per_credit NUMERIC(6,2) NOT NULL CHECK (hours_per_credit > 0),
    max_credits_per_semester NUMERIC(5,2),
    effective_from DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 20. Student Credit Records (Institution-approved credits — Section 10.2)
CREATE TABLE education.student_credit_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    institution_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    credit_framework_id UUID REFERENCES education.credit_frameworks(id),
    credits_earned NUMERIC(5,2) NOT NULL CHECK (credits_earned >= 0),
    academic_term VARCHAR(50),
    source_type VARCHAR(50) NOT NULL,
    source_reference_id UUID,
    awarded_by_user_id UUID REFERENCES identity.users(id),
    awarded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 21. Student Attendance (Section 10.2)
CREATE TABLE education.student_attendance (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    enrolment_id UUID REFERENCES education.student_enrolments(id),
    project_id UUID REFERENCES education.student_projects(id),
    training_programme_id UUID REFERENCES education.training_programmes(id),
    attendance_date DATE NOT NULL,
    hours_logged NUMERIC(5,2) CHECK (hours_logged >= 0 AND hours_logged <= 24),
    status VARCHAR(20) NOT NULL DEFAULT 'present'
        CHECK (status IN ('present', 'absent', 'excused', 'field_duty')),
    verified_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 22. Student Achievements (Section 10.2)
CREATE TABLE education.student_achievements (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    category VARCHAR(50) NOT NULL
        CHECK (category IN ('academic', 'sports', 'innovation', 'community_service', 'arts_culture', 'leadership')),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    achieved_on DATE,
    issuing_body VARCHAR(200),
    evidence_file_id UUID REFERENCES platform.files(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 10.3 RURAL DEVELOPMENT CREDITS
-- Strict separation between hours contributed, project completed, evaluated,
-- and institution-approved academic credits awarded.
-- ----------------------------------------------------------------------------

CREATE TABLE education.rural_credit_programmes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    institution_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    credit_framework_id UUID REFERENCES education.credit_frameworks(id),
    title VARCHAR(220) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    required_hours NUMERIC(7,1) NOT NULL CHECK (required_hours > 0),
    credit_value NUMERIC(5,2) NOT NULL CHECK (credit_value > 0),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('draft', 'active', 'closed', 'archived')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE education.rural_credit_enrolments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    programme_id UUID NOT NULL REFERENCES education.rural_credit_programmes(id) ON DELETE CASCADE,
    student_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    enrolment_status VARCHAR(30) NOT NULL DEFAULT 'enrolled'
        CHECK (enrolment_status IN ('applied', 'enrolled', 'completed', 'withdrawn')),
    enrolled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (programme_id, student_user_id)
);

CREATE TABLE education.rural_credit_projects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    programme_id UUID NOT NULL REFERENCES education.rural_credit_programmes(id),
    enrolment_id UUID NOT NULL REFERENCES education.rural_credit_enrolments(id),
    mission_id UUID NOT NULL REFERENCES missions.missions(id),
    student_project_id UUID REFERENCES education.student_projects(id),
    community_id UUID REFERENCES communities.communities(id),
    hours_contributed NUMERIC(8,2) NOT NULL DEFAULT 0 CHECK (hours_contributed >= 0),
    project_completed BOOLEAN NOT NULL DEFAULT FALSE,
    completed_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL DEFAULT 'in_progress'
        CHECK (status IN ('proposed', 'approved', 'in_progress', 'submitted', 'evaluated', 'credit_decided')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE education.rural_credit_supervisors (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    rural_credit_project_id UUID NOT NULL REFERENCES education.rural_credit_projects(id) ON DELETE CASCADE,
    supervisor_user_id UUID NOT NULL REFERENCES identity.users(id),
    supervisor_role VARCHAR(40) NOT NULL
        CHECK (supervisor_role IN ('faculty_mentor', 'field_supervisor', 'community_mentor')),
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (rural_credit_project_id, supervisor_user_id, supervisor_role)
);

CREATE TABLE education.rural_credit_assessments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    rural_credit_project_id UUID NOT NULL REFERENCES education.rural_credit_projects(id) ON DELETE CASCADE,
    evaluator_user_id UUID NOT NULL REFERENCES identity.users(id),
    marks_awarded NUMERIC(6,2),
    max_marks NUMERIC(6,2),
    recommendation VARCHAR(40) NOT NULL
        CHECK (recommendation IN ('recommend_full_credit', 'recommend_partial_credit', 'revise_and_resubmit', 'do_not_recommend')),
    remarks TEXT,
    assessed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE education.rural_credit_awards (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    rural_credit_project_id UUID NOT NULL REFERENCES education.rural_credit_projects(id),
    assessment_id UUID REFERENCES education.rural_credit_assessments(id),
    institution_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    approved_by_user_id UUID REFERENCES identity.users(id),
    credits_awarded NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (credits_awarded >= 0),
    award_status VARCHAR(30) NOT NULL DEFAULT 'pending_institution_decision'
        CHECK (award_status IN ('pending_institution_decision', 'approved', 'partially_approved', 'rejected')),
    decision_notes TEXT,
    decided_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (rural_credit_project_id)
);
