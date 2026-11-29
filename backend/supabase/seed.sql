-- ============================================================================
-- Chroniva — Seed initial : Offres Freemium officielles (Section 2 du CDC)
-- ============================================================================

insert into public.plans (code, name, price_monthly, currency, max_active_projects, features)
values
  (
    'free',
    'Free',
    0,
    'XOF',
    3,
    '{
      "dashboard": true,
      "tasks": true,
      "calendar": true,
      "sync": true,
      "basic_reminders": true,
      "habits": false,
      "advanced_stats": false,
      "full_focus": false,
      "ai_assistant": false
    }'::jsonb
  ),
  (
    'plus',
    'Plus',
    2000,
    'XOF',
    null,
    '{
      "dashboard": true,
      "tasks": true,
      "calendar": true,
      "sync": true,
      "basic_reminders": true,
      "habits": true,
      "goals": true,
      "notes": true,
      "advanced_stats": true,
      "advanced_recurrence": true,
      "full_focus": true,
      "ai_assistant": false
    }'::jsonb
  ),
  (
    'pro',
    'Pro',
    4000,
    'XOF',
    null,
    '{
      "dashboard": true,
      "tasks": true,
      "calendar": true,
      "sync": true,
      "basic_reminders": true,
      "habits": true,
      "goals": true,
      "notes": true,
      "advanced_stats": true,
      "advanced_recurrence": true,
      "full_focus": true,
      "ai_assistant": true,
      "ai_schedule_generation": true,
      "ai_overload_detection": true
    }'::jsonb
  )
on conflict (code) do update
set
  name = excluded.name,
  price_monthly = excluded.price_monthly,
  currency = excluded.currency,
  max_active_projects = excluded.max_active_projects,
  features = excluded.features,
  updated_at = now();
