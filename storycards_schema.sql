-- ═══════════════════════════════════════════════════════════════════
-- LazyPO — Storycards (onglet 🗂️ du Knowledge Quiz, quiz.html)
-- ───────────────────────────────────────────────────────────────────
-- Pourquoi : des textes courts à apprendre par cœur, un thème par carte
-- (ex. « Presentation » — le texte pour se présenter). On les ajoute, on
-- les relit en passant de l'une à l'autre, on les modifie, on les supprime.
--
-- À exécuter une fois dans le SQL Editor Supabase. Idempotent.
-- Sans cette table, l'onglet fonctionne quand même : les cartes vivent
-- dans le localStorage du navigateur (clé `lazypo_storycards`) et l'onglet
-- l'annonce. Au premier chargement après cette migration, les cartes
-- écrites en local montent toutes seules en base, puis le local est vidé.
-- ═══════════════════════════════════════════════════════════════════

create table if not exists public.storycards (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  theme       text not null check (char_length(theme) between 1 and 120),
  description text not null default '' check (char_length(description) <= 10000),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

comment on table public.storycards is
  'Storycards du Knowledge Quiz : un thème + un texte court à apprendre. '
  'L''ordre d''affichage est created_at croissant (la plus ancienne = carte 01).';

-- RLS : chacun ne lit et n'écrit que ses cartes
alter table public.storycards enable row level security;
drop policy if exists "own_storycards" on public.storycards;
create policy "own_storycards" on public.storycards
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create index if not exists storycards_user_time on public.storycards (user_id, created_at);

-- Vérification :
-- select theme, char_length(description) as chars, created_at from public.storycards order by created_at;
