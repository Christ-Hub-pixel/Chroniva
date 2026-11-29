-- ============================================================================
-- Chroniva — Migration 0002 : Politiques RLS & Contrôle serveur des droits
-- Conforme aux Sections 9, 11, 12, 13, 15 du Cahier des charges v1.0
-- ============================================================================

-- 1. Helper serveur : plan actif de l'utilisateur courant
create or replace function public.get_user_active_plan(p_user_id uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (
      select s.plan_code
      from public.subscriptions s
      where s.user_id = p_user_id
        and s.status in ('active', 'trialing')
        and (s.current_period_end is null or s.current_period_end > now())
      order by case s.plan_code when 'pro' then 3 when 'plus' then 2 else 1 end desc
      limit 1
    ),
    'free'
  );
$$;

-- 2. Contrôle serveur : limite de 3 projets actifs pour l'offre Free (Section 2 & 12)
create or replace function public.enforce_project_plan_limit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_plan text;
  v_max_projects integer;
  v_active_count integer;
begin
  if new.status <> 'active' or new.deleted_at is not null then
    return new;
  end if;

  v_plan := public.get_user_active_plan(new.user_id);
  select max_active_projects into v_max_projects from public.plans where code = v_plan;

  if v_max_projects is null then
    return new; -- Plus / Pro = illimité
  end if;

  select count(*) into v_active_count
  from public.projects
  where user_id = new.user_id
    and status = 'active'
    and deleted_at is null
    and id <> coalesce(new.id, '00000000-0000-0000-0000-000000000000'::uuid);

  if v_active_count >= v_max_projects then
    raise exception 'Limite atteinte : l''offre Free autorise au maximum % projets actifs.', v_max_projects
      using errcode = 'P0001';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_projects_plan_limit on public.projects;
create trigger trg_projects_plan_limit
  before insert or update on public.projects
  for each row execute function public.enforce_project_plan_limit();

-- 3. Activation RLS sur toutes les tables
do $$
declare
  tbl text;
begin
  foreach tbl in array array[
    'profiles', 'user_preferences', 'categories', 'recurring_rules',
    'projects', 'tasks', 'subtasks', 'events', 'goals', 'habits',
    'habit_logs', 'notes', 'reminders', 'time_sessions', 'notifications',
    'devices', 'plans', 'subscriptions', 'transactions', 'billing_events',
    'ai_suggestions', 'audit_logs'
  ] loop
    execute format('alter table public.%I enable row level security;', tbl);
  end loop;
end $$;

-- 4. Politiques : profiles (accès uniquement à son propre profil)
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own" on public.profiles
  for select using (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
  for update using (auth.uid() = id)
  with check (auth.uid() = id and is_admin = false);

-- 5. Politiques CRUD propriétaire strict sur les tables personnelles
do $$
declare
  tbl text;
begin
  foreach tbl in array array[
    'user_preferences', 'categories', 'recurring_rules',
    'projects', 'tasks', 'subtasks', 'events', 'goals', 'habits',
    'habit_logs', 'notes', 'reminders', 'time_sessions', 'notifications',
    'devices', 'ai_suggestions'
  ] loop
    execute format('drop policy if exists "%I_select_own" on public.%I;', tbl, tbl);
    execute format('create policy "%I_select_own" on public.%I for select using (auth.uid() = user_id);', tbl, tbl);

    execute format('drop policy if exists "%I_insert_own" on public.%I;', tbl, tbl);
    execute format('create policy "%I_insert_own" on public.%I for insert with check (auth.uid() = user_id);', tbl, tbl);

    execute format('drop policy if exists "%I_update_own" on public.%I;', tbl, tbl);
    execute format('create policy "%I_update_own" on public.%I for update using (auth.uid() = user_id) with check (auth.uid() = user_id);', tbl, tbl);

    execute format('drop policy if exists "%I_delete_own" on public.%I;', tbl, tbl);
    execute format('create policy "%I_delete_own" on public.%I for delete using (auth.uid() = user_id);', tbl, tbl);
  end loop;
end $$;

-- 6. Politiques : plans (lecture publique, écriture serveur uniquement)
drop policy if exists "plans_read_all" on public.plans;
create policy "plans_read_all" on public.plans
  for select using (is_active = true);

-- 7. Politiques : subscriptions & transactions (lecture seule pour le propriétaire, écriture serveur uniquement)
drop policy if exists "subscriptions_select_own" on public.subscriptions;
create policy "subscriptions_select_own" on public.subscriptions
  for select using (auth.uid() = user_id);

drop policy if exists "transactions_select_own" on public.transactions;
create policy "transactions_select_own" on public.transactions
  for select using (auth.uid() = user_id);

-- billing_events et audit_logs : aucune policy publique/utilisateur -> accessibles uniquement par service_role (Edge Functions / Backend)
