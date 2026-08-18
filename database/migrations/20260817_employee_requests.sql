-- HRMS SaaS: Employee Requests Module Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

CREATE TABLE IF NOT EXISTS public.employee_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    request_type VARCHAR(64) NOT NULL, -- ATTENDANCE_REGULARIZATION, WFH, HR_GENERAL, OVERTIME, EXPENSE, TRAVEL, DOCUMENT
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING', -- PENDING, APPROVED, REJECTED, CANCELLED
    priority VARCHAR(20) NOT NULL DEFAULT 'MEDIUM', -- LOW, MEDIUM, HIGH, URGENT
    start_date DATE,
    end_date DATE,
    amount NUMERIC(10, 2),
    attachment_path TEXT,
    metadata JSONB DEFAULT '{}'::jsonb,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    resolved_at TIMESTAMPTZ,
    resolved_by VARCHAR(64),
    rejection_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_emp_requests_emp ON public.employee_requests(company_id, employee_id, status);
CREATE INDEX IF NOT EXISTS idx_emp_requests_type ON public.employee_requests(company_id, request_type);
CREATE INDEX IF NOT EXISTS idx_emp_requests_created ON public.employee_requests(created_at DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE public.employee_requests ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Employees can view own requests"
    ON public.employee_requests FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

CREATE POLICY "Employees can submit own requests"
    ON public.employee_requests FOR INSERT
    WITH CHECK (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

CREATE POLICY "Employees can cancel pending requests"
    ON public.employee_requests FOR UPDATE
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id') AND
        status = 'PENDING'
    )
    WITH CHECK (status = 'CANCELLED');
