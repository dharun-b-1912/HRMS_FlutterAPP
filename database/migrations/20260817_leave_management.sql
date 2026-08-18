-- HRMS SaaS: Leave Management Module Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

-- 1. Leave Types Table
CREATE TABLE IF NOT EXISTS public.leave_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(32) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    allows_half_day BOOLEAN NOT NULL DEFAULT true,
    requires_attachment BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_company_leave_code UNIQUE (company_id, code)
);

-- 2. Employee Leave Balances Table
CREATE TABLE IF NOT EXISTS public.employee_leave_balances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    leave_type_id UUID NOT NULL REFERENCES public.leave_types(id) ON DELETE CASCADE,
    allocated_days NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    used_days NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    pending_days NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    available_days NUMERIC(5, 2) GENERATED ALWAYS AS (allocated_days - used_days - pending_days) STORED,
    year INT NOT NULL DEFAULT EXTRACT(YEAR FROM CURRENT_DATE),
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_emp_leave_type_year UNIQUE (company_id, employee_id, leave_type_id, year)
);

-- 3. Leave Requests Table
CREATE TABLE IF NOT EXISTS public.leave_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    leave_type_id UUID NOT NULL REFERENCES public.leave_types(id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    day_type VARCHAR(20) NOT NULL DEFAULT 'FULL_DAY', -- FULL_DAY, HALF_DAY
    half_day_period VARCHAR(20), -- FIRST_HALF, SECOND_HALF
    requested_days NUMERIC(5, 2) NOT NULL,
    reason TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING', -- PENDING, APPROVED, REJECTED, CANCELLED
    attachment_path TEXT,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    approved_at TIMESTAMPTZ,
    rejected_at TIMESTAMPTZ,
    cancelled_at TIMESTAMPTZ,
    approved_by VARCHAR(64),
    rejected_by VARCHAR(64),
    rejection_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT chk_leave_dates CHECK (end_date >= start_date)
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_leave_types_company ON public.leave_types(company_id);
CREATE INDEX IF NOT EXISTS idx_leave_balances_emp ON public.employee_leave_balances(company_id, employee_id);
CREATE INDEX IF NOT EXISTS idx_leave_requests_emp ON public.leave_requests(company_id, employee_id, status);

-- Enable Row Level Security (RLS)
ALTER TABLE public.leave_types ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employee_leave_balances ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leave_requests ENABLE ROW LEVEL SECURITY;

-- RLS Policies for Leave Types (Company isolation)
CREATE POLICY "Employees can view active leave types for their company"
    ON public.leave_types FOR SELECT
    USING (company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id'));

-- RLS Policies for Employee Leave Balances (Employee isolation)
CREATE POLICY "Employees can view own leave balances"
    ON public.employee_leave_balances FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

-- RLS Policies for Leave Requests
CREATE POLICY "Employees can view own leave requests"
    ON public.leave_requests FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

CREATE POLICY "Employees can submit own leave requests"
    ON public.leave_requests FOR INSERT
    WITH CHECK (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

CREATE POLICY "Employees can cancel pending leave requests"
    ON public.leave_requests FOR UPDATE
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id') AND
        status = 'PENDING'
    )
    WITH CHECK (status = 'CANCELLED');
