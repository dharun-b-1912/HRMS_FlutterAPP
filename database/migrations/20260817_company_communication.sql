-- HRMS SaaS: Company Communication & Announcements Migration
-- PostgreSQL Schema & Row Level Security (RLS) Policies

CREATE TABLE IF NOT EXISTS public.company_announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    title VARCHAR(255) NOT NULL,
    summary TEXT NOT NULL,
    content TEXT NOT NULL,
    category VARCHAR(64) NOT NULL DEFAULT 'General', -- Policy, Memo, Circular, General, Event
    priority VARCHAR(32) NOT NULL DEFAULT 'Normal', -- Normal, Important, Urgent
    author_name VARCHAR(100) NOT NULL DEFAULT 'Executive Office',
    requires_acknowledgement BOOLEAN NOT NULL DEFAULT FALSE,
    attachment_name VARCHAR(255),
    published_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE TABLE IF NOT EXISTS public.announcement_reads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    announcement_id UUID NOT NULL REFERENCES public.company_announcements(id) ON DELETE CASCADE,
    read_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    UNIQUE(employee_id, announcement_id)
);

CREATE TABLE IF NOT EXISTS public.announcement_acknowledgements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id VARCHAR(64) NOT NULL,
    employee_id VARCHAR(64) NOT NULL,
    announcement_id UUID NOT NULL REFERENCES public.company_announcements(id) ON DELETE CASCADE,
    acknowledged_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    UNIQUE(employee_id, announcement_id)
);

-- Enable RLS
ALTER TABLE public.company_announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcement_reads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcement_acknowledgements ENABLE ROW LEVEL SECURITY;

-- RLS Policy: Employees can view announcements for their company
CREATE POLICY "Employees can view company announcements"
    ON public.company_announcements FOR SELECT
    USING (company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id'));

-- RLS Policy: Employees manage their own read status
CREATE POLICY "Employees manage own announcement reads"
    ON public.announcement_reads FOR ALL
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );

-- RLS Policy: Employees manage their own acknowledgements
CREATE POLICY "Employees manage own announcement acknowledgements"
    ON public.announcement_acknowledgements FOR ALL
    USING (
        company_id = (auth.jwt() -> 'user_metadata' ->> 'company_id') AND
        employee_id = (auth.jwt() -> 'user_metadata' ->> 'employee_id')
    );
