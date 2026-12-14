-- Deep catch: paste this whole file into Supabase > SQL Editor > New query, then Run.
-- Players sign in anonymously (no email), so each browser gets its own auth.uid().

create table if not exists public.puzzles (
  id text primary key check (char_length(id) <= 40),
  title text not null check (char_length(title) between 1 and 60),
  rounds jsonb not null check (jsonb_typeof(rounds) = 'array' and jsonb_array_length(rounds) between 1 and 10 and pg_column_size(rounds) < 200000),
  by_id uuid not null default auth.uid(),
  by_name text not null default '' check (char_length(by_name) <= 30),
  created_at timestamptz not null default now()
);

create table if not exists public.scores (
  user_id uuid not null default auth.uid(),
  puzzle_id text not null check (char_length(puzzle_id) <= 40),
  name text not null default '' check (char_length(name) <= 30),
  pts int not null check (pts between 0 and 1500),
  picks jsonb not null default '[]'::jsonb check (jsonb_typeof(picks) = 'array' and jsonb_array_length(picks) <= 10),
  updated_at timestamptz not null default now(),
  primary key (user_id, puzzle_id)
);

alter table public.puzzles enable row level security;
alter table public.scores enable row level security;

-- Everyone signed in (including anonymous players) can read.
drop policy if exists "read puzzles" on public.puzzles;
create policy "read puzzles" on public.puzzles for select to authenticated using (true);
drop policy if exists "read scores" on public.scores;
create policy "read scores" on public.scores for select to authenticated using (true);

-- You can only create puzzles as yourself, and delete your own.
drop policy if exists "add puzzles" on public.puzzles;
create policy "add puzzles" on public.puzzles for insert to authenticated with check (by_id = auth.uid());
drop policy if exists "delete own puzzles" on public.puzzles;
create policy "delete own puzzles" on public.puzzles for delete to authenticated using (by_id = auth.uid());

-- You can only write your own scores.
drop policy if exists "add own scores" on public.scores;
create policy "add own scores" on public.scores for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "update own scores" on public.scores;
create policy "update own scores" on public.scores for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
