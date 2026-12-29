-- AI Resume ATS Scorer — Supabase Database Schema
-- Run this in Supabase Dashboard -> SQL Editor -> New query.

create table if not exists public.analyses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  filename text not null,
  ats_score double precision default 0,
  keyword_match double precision default 0,
  missing_keywords jsonb default '[]'::jsonb,
  analysis_result jsonb default '{}'::jsonb,
  created_at timestamptz default now()
);

create index if not exists idx_analyses_user_created
  on public.analyses (user_id, created_at desc);

alter table public.analyses enable row level security;

create policy "Users can view own analyses"
  on public.analyses for select
  using (auth.uid() = user_id);

create policy "Users can insert own analyses"
  on public.analyses for insert
  with check (auth.uid() = user_id);

create policy "Users can delete own analyses"
  on public.analyses for delete
  using (auth.uid() = user_id);
