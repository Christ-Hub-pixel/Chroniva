-- ============================================================================
-- Chroniva — Migration 0001 : Schéma initial complet (21 tables + audit_logs)
-- Conforme au Cahier des charges v1.0 (Sections 9, 10, 11, 12, 13)
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. Fonctions utilitaires de triggers (updated_at + sync_version hors-ligne)
-- ----------------------------------------------------------------------------
create or replace function public.set_updated_at_and_version()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  new.sync_version = coalesce(old.sync_version, 1) + 1;
  return new;
end;
$$;

create or replace function public.set_updated_at_only()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ----------------------------------------------------------------------------
-- 2. Profils & Préférences utilisateur
-- ----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text not null default '',
  avatar_url text,
  role_profile text not null default 'Personnel',
  account_status text not null default 'active' check (account_status in ('active', 'suspended', 'deleted')),
  is_admin boolean not null default false,
  onboarding_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_preferences (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  language text not null default 'fr' check (language in ('fr', 'en')),
  timezone text not null default 'UTC',
  theme text not null default 'system' check (theme in ('light', 'dark', 'system')),
  work_start_time time not null default '08:30',
  work_end_time time not null default '18:00',
  default_focus_minutes integer not null default 25 check (default_focus_minutes between 5 and 180),
  morning_summary_enabled boolean not null default true,
  conflict_alerts_enabled boolean not null default true,
  ai_consent_enabled boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 3. Catégories & Règles de récurrence
-- ----------------------------------------------------------------------------
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  color_hex text not null default '#3B82F6',
  icon_key text not null default 'label',
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.recurring_rules (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  frequency text not null check (frequency in ('daily', 'weekly', 'monthly', 'yearly', 'custom')),
  interval_value integer not null default 1 check (interval_value >= 1),
  by_weekdays smallint[],
  timezone text not null default 'UTC',
  until_at timestamptz,
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- ----------------------------------------------------------------------------
-- 4. Projets, Tâches & Sous-tâches
-- ----------------------------------------------------------------------------
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text not null default '',
  color_hex text not null default '#3B82F6',
  priority text not null default 'normale' check (priority in ('basse', 'normale', 'haute', 'urgente')),
  status text not null default 'active' check (status in ('active', 'completed', 'archived')),
  start_date date,
  due_date date,
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint projects_dates_valid check (due_date is null or start_date is null or due_date >= start_date)
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  recurring_rule_id uuid references public.recurring_rules(id) on delete set null,
  title text not null,
  description text not null default '',
  priority text not null default 'normale' check (priority in ('basse', 'normale', 'haute', 'urgente')),
  status text not null default 'todo' check (status in ('todo', 'in_progress', 'done', 'overdue', 'archived')),
  due_at timestamptz,
  estimated_minutes integer not null default 30 check (estimated_minutes >= 0),
  completed_at timestamptz,
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.subtasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid not null references public.tasks(id) on delete cascade,
  title text not null,
  is_done boolean not null default false,
  sort_order integer not null default 0,
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

-- ----------------------------------------------------------------------------
-- 5. Planning / Événements (fin strictement postérieure au début — Section 12)
-- ----------------------------------------------------------------------------
create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  recurring_rule_id uuid references public.recurring_rules(id) on delete set null,
  title text not null,
  description text not null default '',
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  timezone text not null default 'UTC',
  color_hex text not null default '#3B82F6',
  is_focus_block boolean not null default false,
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint events_end_after_start check (ends_at > starts_at)
);

-- ----------------------------------------------------------------------------
-- 6. Objectifs, Habitudes & Journaux d'habitudes
-- ----------------------------------------------------------------------------
create table if not exists public.goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  title text not null,
  scope text not null default 'personal' check (scope in ('personal', 'professional')),
  current_value numeric not null default 0 check (current_value >= 0),
  target_value numeric not null check (target_value > 0),
  unit text not null default 'unités',
  due_date date,
  status text not null default 'active' check (status in ('active', 'achieved', 'archived')),
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.habits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  icon_key text not null default 'bolt',
  frequency text not null default 'daily' check (frequency in ('daily', 'weekly', 'custom')),
  active_days smallint[] not null default array[1,2,3,4,5,6,7],
  reminder_time time,
  current_streak integer not null default 0 check (current_streak >= 0),
  best_streak integer not null default 0 check (best_streak >= 0),
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.habit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  habit_id uuid not null references public.habits(id) on delete cascade,
  logged_date date not null,
  completed boolean not null default true,
  note text not null default '',
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (habit_id, logged_date)
);

-- ----------------------------------------------------------------------------
-- 7. Notes, Rappels, Sessions Focus, Notifications & Appareils
-- ----------------------------------------------------------------------------
create table if not exists public.notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  title text not null,
  content text not null default '',
  is_pinned boolean not null default false,
  is_archived boolean not null default false,
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  entity_type text not null check (entity_type in ('task', 'event', 'habit', 'goal', 'focus')),
  entity_id uuid not null,
  remind_at timestamptz not null,
  timezone text not null default 'UTC',
  sent_at timestamptz,
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.time_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete set null,
  project_id uuid references public.projects(id) on delete set null,
  started_at timestamptz not null,
  ended_at timestamptz,
  duration_seconds integer not null default 0 check (duration_seconds >= 0),
  session_type text not null default 'pomodoro' check (session_type in ('pomodoro', 'deep_work', 'free')),
  status text not null default 'completed' check (status in ('running', 'paused', 'completed', 'cancelled')),
  sync_version integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category text not null default 'system' check (category in ('task', 'event', 'habit', 'focus', 'summary', 'billing', 'ai', 'system')),
  title text not null,
  body text not null default '',
  is_read boolean not null default false,
  read_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  platform text not null check (platform in ('web', 'android', 'ios', 'windows', 'macos')),
  device_name text not null default '',
  push_token text,
  last_sync_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 8. Plans, Abonnements, Transactions, Événements facturation & Suggestions IA
-- ----------------------------------------------------------------------------
create table if not exists public.plans (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code in ('free', 'plus', 'pro')),
  name text not null,
  price_monthly integer not null default 0 check (price_monthly >= 0),
  currency text not null default 'XOF',
  max_active_projects integer, -- null = illimité
  features jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_code text not null references public.plans(code),
  provider text not null default 'none' check (provider in ('none', 'fedapay', 'cinetpay', 'paydunya', 'flutterwave', 'stripe', 'google_play', 'apple_iap')),
  external_subscription_id text,
  status text not null default 'active' check (status in ('active', 'trialing', 'past_due', 'cancelled', 'expired')),
  current_period_start timestamptz not null default now(),
  current_period_end timestamptz,
  cancel_at_period_end boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subscription_id uuid references public.subscriptions(id) on delete set null,
  provider text not null,
  external_transaction_id text,
  idempotency_key text not null unique,
  amount integer not null check (amount >= 0),
  currency text not null default 'XOF',
  status text not null check (status in ('pending', 'succeeded', 'failed', 'refunded')),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.billing_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  external_event_id text not null,
  event_type text not null,
  payload jsonb not null default '{}'::jsonb,
  processed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (provider, external_event_id)
);

create table if not exists public.ai_suggestions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  suggestion_type text not null check (suggestion_type in ('schedule_generation', 'prioritization', 'reorganization', 'overload_alert', 'daily_summary')),
  summary text not null,
  proposed_changes jsonb not null default '{}'::jsonb,
  status text not null default 'pending' check (status in ('pending', 'confirmed', 'rejected', 'expired')),
  confirmed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Journal d'audit interne (Section 13 — traçabilité admin & sécurité)
create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null,
  target_type text not null,
  target_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 9. Index de performance & synchronisation
-- ----------------------------------------------------------------------------
create index if not exists idx_tasks_user_status on public.tasks (user_id, status) where deleted_at is null;
create index if not exists idx_tasks_user_sync on public.tasks (user_id, updated_at);
create index if not exists idx_subtasks_task on public.subtasks (task_id) where deleted_at is null;
create index if not exists idx_projects_user_status on public.projects (user_id, status) where deleted_at is null;
create index if not exists idx_events_user_range on public.events (user_id, starts_at, ends_at) where deleted_at is null;
create index if not exists idx_habits_user on public.habits (user_id) where deleted_at is null;
create index if not exists idx_habit_logs_user_date on public.habit_logs (user_id, logged_date);
create index if not exists idx_notes_user_pinned on public.notes (user_id, is_pinned, updated_at) where deleted_at is null;
create index if not exists idx_time_sessions_user_started on public.time_sessions (user_id, started_at);
create index if not exists idx_reminders_pending on public.reminders (remind_at) where sent_at is null and deleted_at is null;
create index if not exists idx_notifications_user_unread on public.notifications (user_id, is_read, created_at desc);
create index if not exists idx_subscriptions_user_active on public.subscriptions (user_id, status);

-- ----------------------------------------------------------------------------
-- 10. Triggers automatiques (updated_at / sync_version + création profil auto)
-- ----------------------------------------------------------------------------
do $$
declare
  tbl text;
begin
  foreach tbl in array array[
    'categories', 'recurring_rules', 'projects', 'tasks', 'subtasks',
    'events', 'goals', 'habits', 'habit_logs', 'notes', 'reminders', 'time_sessions'
  ] loop
    execute format('drop trigger if exists trg_%I_sync_update on public.%I;', tbl, tbl);
    execute format(
      'create trigger trg_%I_sync_update before update on public.%I for each row execute function public.set_updated_at_and_version();',
      tbl, tbl
    );
  end loop;

  foreach tbl in array array[
    'profiles', 'user_preferences', 'notifications', 'devices',
    'plans', 'subscriptions', 'transactions', 'ai_suggestions'
  ] loop
    execute format('drop trigger if exists trg_%I_updated_at on public.%I;', tbl, tbl);
    execute format(
      'create trigger trg_%I_updated_at before update on public.%I for each row execute function public.set_updated_at_only();',
      tbl, tbl
    );
  end loop;
end $$;

-- Initialisation automatique d'un nouvel utilisateur Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name)
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data ->> 'full_name', '')
  )
  on conflict (id) do nothing;

  insert into public.user_preferences (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  if exists (select 1 from public.plans where code = 'free') then
    insert into public.subscriptions (user_id, plan_code, provider, status)
    values (new.id, 'free', 'none', 'active');
  end if;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
