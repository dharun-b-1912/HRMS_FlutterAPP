-- HRMS SaaS: Employee Documents Module Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

CREATE TABLE IF NOT EXISTS public.employee_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    title VARCHAR(255) NOT NULL,
    category VARCHAR(64) NOT NULL DEFAULT 'Employment',
    description TEXT,
    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(32) NOT NULL DEFAULT 'PDF',
    file_size VARCHAR(32) NOT NULL DEFAULT '1.2 MB',
    storage_path TEXT NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'Available',
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Index for tenant and category queries
CREATE INDEX IF NOT EXISTS idx_emp_docs_search 
    ON public.employee_documents(company_id, employee_id, category, uploaded_at DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE public.employee_documents ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Employees can view own documents
CREATE POLICY "Employees can view own documents"
    ON public.employee_documents FOR SELECT
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );
