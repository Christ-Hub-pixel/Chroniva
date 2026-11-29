# Chroniva — Backend Supabase (Phase 1)

Ce dossier contient le socle PostgreSQL / Supabase complet de **Chroniva** :

- `migrations/202611290001_initial_schema.sql` : les **21 tables** du cahier des charges + `audit_logs`, contraintes métier (`ends_at > starts_at`, idempotence des transactions, versions de synchronisation hors-ligne `sync_version` + `deleted_at`), index et trigger automatique `handle_new_user()`.
- `migrations/202611290002_rls_policies.sql` : activation **Row Level Security (RLS)** sur toutes les tables, isolation stricte par `auth.uid() = user_id`, lecture seule sur `subscriptions` / `transactions` et contrôle serveur de la limite de **3 projets actifs** sur l'offre Free.
- `seed.sql` : initialisation des 3 offres **Free (0 FCFA)**, **Plus (2 000 FCFA/mois)** et **Pro (4 000 FCFA/mois)**.

## Déploiement rapide sur Supabase (2 minutes)

1. Crée un projet sur [supabase.com](https://supabase.com).
2. Ouvre **SQL Editor** dans ton projet Supabase et exécute dans l'ordre :
   1. `migrations/202611290001_initial_schema.sql`
   2. `migrations/202611290002_rls_policies.sql`
   3. `seed.sql`
3. Va dans **Project Settings → API** et récupère :
   - **Project URL** (`SUPABASE_URL`)
   - **anon / public key** (`SUPABASE_ANON_KEY`)
4. Communique uniquement ces deux valeurs (jamais `service_role`) pour lancer la **Phase 2 (connexion du site web)** et la **Phase 3 (connexion Flutter)**.
