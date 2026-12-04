-- ════════════════════════════════════════════════════════════════
-- LazyPO — Quiz : progression du mode « Niveaux »
-- ────────────────────────────────────────────────────────────────
-- Pourquoi : l'onglet Quiz propose une échelle de niveaux (le vocabulaire
-- par tranches de 300 mots : 10 étapes de 30 mots à 90 %, puis un examen
-- de 50 mots à 90 % qui débloque le niveau suivant). Cette table garde,
-- par utilisateur, les étapes et examens validés, pour que la progression
-- suive d'un appareil à l'autre.
--
-- Une ligne par utilisateur, tout l'état dans `state` (jsonb) :
--   { "NL": { "levels": { "1": {
--       "steps": { "1": { "best": 0.93, "tries": 2, "passed_at": "…" }, … },
--       "exam":  { "best": 0.94, "tries": 1, "passed_at": "…" },
--       "star":  { … },                    -- examen en sens inverse
--       "missed": ["<word_id>", …], "missed_at": "…"
--   } } } }
-- Le front fusionne ce qu'il lit avec ce qu'il a (meilleur score, première
-- date de réussite) avant d'écrire : deux appareils ne s'écrasent pas.
--
-- Idempotent : peut être relancé sans effet de bord.
-- Sans ce script, le front fonctionne quand même : la progression reste
-- dans le navigateur (localStorage `lazypo_quiz_levels`) et la carte des
-- niveaux le signale.
-- ════════════════════════════════════════════════════════════════

create table if not exists public.quiz_levels (
  user_id     uuid primary key references auth.users(id) on delete cascade,
  state       jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now()
);

comment on table public.quiz_levels is
  'Mode Niveaux du Knowledge Quiz : étapes et examens validés, par utilisateur (state jsonb).';

alter table public.quiz_levels enable row level security;
drop policy if exists "own_quiz_levels" on public.quiz_levels;
create policy "own_quiz_levels" on public.quiz_levels
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Vérification :
-- select user_id, updated_at, jsonb_object_keys(state) from public.quiz_levels;
