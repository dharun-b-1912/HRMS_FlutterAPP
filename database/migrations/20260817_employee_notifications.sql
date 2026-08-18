-- HRMS SaaS: Employee Notifications Module Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

CREATE TABLE IF NOT EXISTS public.employee_notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    type VARCHAR(64) NOT NULL, -- Attendance, Leave, Request, Payroll, Document, HR, System
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    source_module VARCHAR(64) NOT NULL, -- Attendance, Leave, Requests, Payroll, Documents, HR
    reference_type VARCHAR(64), -- leave_request, request, payslip, document, attendance_correction
    reference_id VARCHAR(64),
    priority VARCHAR(32) NOT NULL DEFAULT 'Normal', -- Normal, Important, Urgent
    is_read BOOLEAN NOT NULL DEFAULT false,
    read_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Indexes for fast tenant lookup & unread queries
CREATE INDEX IF NOT EXISTS idx_emp_notifications_created 
    ON public.employee_notifications(company_id, employee_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_emp_notifications_unread 
    ON public.employee_notifications(company_id, employee_id, is_read);

-- Enable Row Level Security (RLS)
ALTER TABLE public.employee_notifications ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Employees can view own notifications
CREATE POLICY "Employees can view own notifications"
    ON public.employee_notifications FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

-- RLS Policy: Employees can update own notifications read status
CREATE POLICY "Employees can update own notifications read status"
    ON public.employee_notifications FOR UPDATE
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    )
    WITH CHECK (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );
