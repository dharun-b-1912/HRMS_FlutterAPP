-- HRMS SaaS: Employee Performance & Goals Module Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

CREATE TABLE IF NOT EXISTS public.performance_cycles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(64) NOT NULL DEFAULT 'In Progress', -- Not Started, In Progress, Self Review Required, Manager Review, Completed, Closed
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    self_review_due_date DATE NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE TABLE IF NOT EXISTS public.performance_goals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    cycle_id UUID REFERENCES public.performance_cycles(id) ON DELETE SET NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(64) NOT NULL DEFAULT 'Engineering',
    progress NUMERIC(5, 2) NOT NULL DEFAULT 0.00,
    weightage_percent INT NOT NULL DEFAULT 20,
    status VARCHAR(32) NOT NULL DEFAULT 'In Progress', -- Not Started, In Progress, Completed, At Risk, Overdue
    due_date DATE NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE TABLE IF NOT EXISTS public.employee_feedback (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    reviewer_name VARCHAR(100) NOT NULL,
    rating_label VARCHAR(64) NOT NULL DEFAULT 'Exceeds Expectations',
    score NUMERIC(3, 1) NOT NULL DEFAULT 4.5,
    summary TEXT NOT NULL,
    is_published BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_emp_goals_search ON public.performance_goals(company_id, employee_id, cycle_id);
CREATE INDEX IF NOT EXISTS idx_emp_feedback_search ON public.employee_feedback(company_id, employee_id, is_published);

-- Enable Row Level Security (RLS)
ALTER TABLE public.performance_cycles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.performance_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.employee_feedback ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Employees can view performance cycles in company
CREATE POLICY "Employees can view performance cycles"
    ON public.performance_cycles FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id')
    );

-- RLS Policy: Employees can view own goals
CREATE POLICY "Employees can view own goals"
    ON public.performance_goals FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

-- RLS Policy: Employees can update own goal progress
CREATE POLICY "Employees can update own goal progress"
    ON public.performance_goals FOR UPDATE
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    )
    WITH CHECK (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

-- RLS Policy: Employees can view published feedback
CREATE POLICY "Employees can view published feedback"
    ON public.employee_feedback FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id') AND
        is_published = true
    );
