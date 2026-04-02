-- ============================================
-- Kiyo: The Safe Step - Database Setup
-- Run this in Supabase Dashboard > SQL Editor
-- ============================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- 1. Profiles table for authentication roles
create table if not exists profiles (
  id uuid references auth.users on delete cascade primary key,
  role text check (role in ('senior', 'supervisor')),
  full_name text
);

-- 2. Privacy Settings for senior autonomy
create table if not exists privacy_settings (
  senior_id uuid references profiles(id) primary key,
  share_meds boolean default true,
  share_exercise boolean default true,
  share_chat_summary boolean default false
);

-- 3. Health & Med logs
create table if not exists health_logs (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references profiles(id),
  type text check (type in ('medicine', 'exercise')),
  title text,
  is_completed boolean default false,
  created_at timestamptz default now()
);

-- 4. Emergency real-time alerts
create table if not exists emergency_events (
  id uuid default uuid_generate_v4() primary key,
  senior_id uuid references profiles(id),
  event_type text default 'ambulance',
  created_at timestamptz default now()
);

-- 5. Enable Row Level Security on all tables
alter table profiles enable row level security;
alter table privacy_settings enable row level security;
alter table health_logs enable row level security;
alter table emergency_events enable row level security;

-- 6. RLS Policies

-- Profiles: users can read/update their own profile
drop policy if exists "Users can view own profile" on profiles;
create policy "Users can view own profile" on profiles for select using (auth.uid() = id);

drop policy if exists "Users can update own profile" on profiles;
create policy "Users can update own profile" on profiles for update using (auth.uid() = id);

drop policy if exists "Users can insert own profile" on profiles;
create policy "Users can insert own profile" on profiles for insert with check (auth.uid() = id);

-- Privacy: seniors control their own settings
drop policy if exists "Senior can manage own privacy" on privacy_settings;
create policy "Senior can manage own privacy" on privacy_settings for all using (auth.uid() = senior_id);

-- Health logs: users see their own logs
drop policy if exists "Users can view own health logs" on health_logs;
create policy "Users can view own health logs" on health_logs for select using (auth.uid() = user_id);

drop policy if exists "Users can insert own health logs" on health_logs;
create policy "Users can insert own health logs" on health_logs for insert with check (auth.uid() = user_id);

drop policy if exists "Users can update own health logs" on health_logs;
create policy "Users can update own health logs" on health_logs for update using (auth.uid() = user_id);

-- Emergency: seniors can create, all authenticated can view
drop policy if exists "Senior can create emergency" on emergency_events;
create policy "Senior can create emergency" on emergency_events for insert with check (auth.uid() = senior_id);

drop policy if exists "Authenticated can view emergencies" on emergency_events;
create policy "Authenticated can view emergencies" on emergency_events for select using (auth.role() = 'authenticated');

-- 7. Daily AI Summaries (Daily Pulse)
create table if not exists daily_summaries (
  id uuid default uuid_generate_v4() primary key,
  senior_id uuid references profiles(id) on delete cascade,
  content text not null,
  health_score int check (health_score between 1 and 10),
  created_at timestamptz default now()
);
alter table daily_summaries enable row level security;

-- 8. Supervisor-Senior Links (The Handshake)
create table if not exists supervisor_senior_links (
  supervisor_id uuid references profiles(id) on delete cascade,
  senior_id uuid references profiles(id) on delete cascade,
  status text check (status in ('pending', 'active')) default 'pending',
  created_at timestamptz default now(),
  primary key (supervisor_id, senior_id)
);
alter table supervisor_senior_links enable row level security;

-- 9. Chat History (Voice Interactions)
create table if not exists chat_history (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references profiles(id) on delete cascade,
  role text check (role in ('user', 'kiyo')),
  message text not null,
  is_voice boolean default true,
  created_at timestamptz default now()
);
alter table chat_history enable row level security;

-- 10. Advanced RLS Policies for Cross-User Access

-- Daily Summaries: Seniors view their own, linked supervisors view active links
drop policy if exists "Seniors can view own summaries" on daily_summaries;
create policy "Seniors can view own summaries" on daily_summaries for select using (auth.uid() = senior_id);

drop policy if exists "Supervisors can view linked senior summaries" on daily_summaries;
create policy "Supervisors can view linked senior summaries" on daily_summaries for select using (
  exists (
    select 1 from supervisor_senior_links
    where supervisor_id = auth.uid()
    and senior_id = daily_summaries.senior_id
    and status = 'active'
  )
);

-- Links: Both parties can view their links
drop policy if exists "Users can view their own links" on supervisor_senior_links;
create policy "Users can view their own links" on supervisor_senior_links for select using (
  auth.uid() = supervisor_id or auth.uid() = senior_id
);

drop policy if exists "Supervisors can propose links" on supervisor_senior_links;
create policy "Supervisors can propose links" on supervisor_senior_links for insert with check (
  auth.uid() = supervisor_id
);

drop policy if exists "Seniors can accept/reject links" on supervisor_senior_links;
create policy "Seniors can accept/reject links" on supervisor_senior_links for update using (
  auth.uid() = senior_id
);

-- Chat History: Users view their own
drop policy if exists "Users can manage own chat history" on chat_history;
create policy "Users can manage own chat history" on chat_history for all using (auth.uid() = user_id);

-- Health Logs for Supervisors (Privacy-Aware)
drop policy if exists "Supervisors can view linked health logs" on health_logs;
create policy "Supervisors can view linked health logs" on health_logs for select using (
  exists (
    select 1 from supervisor_senior_links l
    join privacy_settings p on p.senior_id = l.senior_id
    where l.supervisor_id = auth.uid()
    and l.senior_id = health_logs.user_id
    and l.status = 'active'
    and (
      (health_logs.type = 'medicine' and p.share_meds = true) or
      (health_logs.type = 'exercise' and p.share_exercise = true)
    )
  )
);
