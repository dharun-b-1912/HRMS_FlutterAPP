-- HRMS SaaS: Employee Payroll Module Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

-- 1. Payslips Master Table
CREATE TABLE IF NOT EXISTS public.payslips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    payroll_period VARCHAR(32) NOT NULL, -- e.g. 'August 2026'
    payroll_period_start DATE NOT NULL,
    payroll_period_end DATE NOT NULL,
    pay_date DATE NOT NULL,
    gross_salary NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    total_earnings NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    total_deductions NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_salary NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    currency VARCHAR(8) NOT NULL DEFAULT 'INR',
    status VARCHAR(20) NOT NULL DEFAULT 'PUBLISHED',
    document_path TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_emp_payslip_period UNIQUE (company_id, employee_id, payroll_period)
);

-- 2. Payslip Earnings Breakdown Table
CREATE TABLE IF NOT EXISTS public.payslip_earnings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payslip_id UUID NOT NULL REFERENCES public.payslips(id) ON DELETE CASCADE,
    component_name VARCHAR(100) NOT NULL,
    amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 3. Payslip Deductions Breakdown Table
CREATE TABLE IF NOT EXISTS public.payslip_deductions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payslip_id UUID NOT NULL REFERENCES public.payslips(id) ON DELETE CASCADE,
    component_name VARCHAR(100) NOT NULL,
    amount NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_payslips_emp ON public.payslips(company_id, employee_id, pay_date DESC);
CREATE INDEX IF NOT EXISTS idx_payslip_earnings_ps ON public.payslip_earnings(payslip_id);
CREATE INDEX IF NOT EXISTS idx_payslip_deductions_ps ON public.payslip_deductions(payslip_id);

-- Enable Row Level Security (RLS)
ALTER TABLE public.payslips ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payslip_earnings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payslip_deductions ENABLE ROW LEVEL SECURITY;

-- RLS Policies (Employee Read-Only)
CREATE POLICY "Employees can view own payslips"
    ON public.payslips FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

CREATE POLICY "Employees can view own payslip earnings"
    ON public.payslip_earnings FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.payslips p
            WHERE p.id = payslip_earnings.payslip_id AND
                  p.company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
                  p.employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
        )
    );

CREATE POLICY "Employees can view own payslip deductions"
    ON public.payslip_deductions FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM public.payslips p
            WHERE p.id = payslip_deductions.payslip_id AND
                  p.company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
                  p.employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
        )
    );
