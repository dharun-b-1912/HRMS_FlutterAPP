-- HRMS SaaS: Employee Learning & Development Module Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

CREATE TABLE IF NOT EXISTS public.learning_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(64) NOT NULL DEFAULT 'Compliance',
    type VARCHAR(32) NOT NULL DEFAULT 'Course', -- Course, Workshop, Webinar, Certification
    status VARCHAR(32) NOT NULL DEFAULT 'In Progress', -- Assigned, In Progress, Completed, Overdue
    progress NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    duration_hours NUMERIC(4, 1) NOT NULL DEFAULT 1.0,
    instructor VARCHAR(100) NOT NULL DEFAULT 'HR & Training Team',
    due_date DATE,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE TABLE IF NOT EXISTS public.employee_certifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    title VARCHAR(255) NOT NULL,
    issuing_authority VARCHAR(100) NOT NULL,
    issue_date DATE NOT NULL,
    expiry_date DATE,
    credential_id VARCHAR(100),
    certificate_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Indexes for search performance
CREATE INDEX IF NOT EXISTS idx_emp_learning_search ON public.learning_items(company_id, employee_id, status);
CREATE INDEX IF NOT EXISTS idx_emp_cert_search ON public.employee_certifications(company_id, employee_id);

-- Enable Row Level Security (RLS)
ALTER TABLE public.learning_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employee_certifications ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Employees can view own assigned learning
CREATE POLICY "Employees can view own learning"
    ON public.learning_items FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

-- RLS Policy: Employees can update own learning progress
CREATE POLICY "Employees can update own learning progress"
    ON public.learning_items FOR UPDATE
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    )
    WITH CHECK (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

-- RLS Policy: Employees can view own certifications
CREATE POLICY "Employees can view own certifications"
    ON public.employee_certifications FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );
