-- =====================================================================
-- Reminders Dashboard — Supabase schema
-- Run this ONCE in your Supabase project's SQL Editor:
--   Supabase dashboard -> SQL Editor -> New query -> paste -> Run
-- =====================================================================

-- 1. The reminders table (mirrors the shape used by the dashboard)
create table if not exists public.reminders (
  id           text primary key,
  title        text not null,
  notes        text not null default '',
  "dueDate"    date not null,
  "dueTime"    text not null default '',
  category     text not null default 'other',
  priority     text not null default 'medium',
  repeat       text not null default 'none',
  completed    boolean not null default false,
  "completedAt" timestamptz default null,
  "createdAt"  timestamptz not null default now()
);

-- Helpful indexes
create index if not exists reminders_due_date_idx  on public.reminders ("dueDate");
create index if not exists reminders_completed_idx on public.reminders (completed);
create index if not exists reminders_priority_idx  on public.reminders (priority);
create index if not exists reminders_category_idx  on public.reminders (category);

-- 2. Row Level Security
-- For a single-user personal tracker we allow all access through the
-- anon key (which is safe to ship in the frontend). If you later add
-- Supabase Auth and want per-user isolation, tighten these policies.
alter table public.reminders enable row level security;

drop policy if exists "public read"  on public.reminders;
drop policy if exists "public write" on public.reminders;
create policy "public read"  on public.reminders for select using (true);
create policy "public write" on public.reminders for all    using (true) with check (true);

-- 3. Enable realtime so edits on one device appear on others instantly.
alter publication supabase_realtime add table public.reminders;

-- 4. Add lastNotified column (run this if updating an existing table)
alter table public.reminders add column if not exists "lastNotified" timestamptz default null;
