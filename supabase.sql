-- Team leaderboard for the volleyball rotation trainer.
-- Paste all of this into the Supabase SQL Editor and press Run. Running it again is safe.
--
-- What the app can do with the public key:
--   * add a score (team, name, game, system, score, XP)
--   * read a team's board through board_xp and board_best, which need the team code
-- It cannot read the whole table, change a score or delete one. You do that in the dashboard.

create table if not exists public.scores (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  team       text not null check (team ~ '^[A-Z0-9-]{2,24}$'),
  player     text not null check (char_length(btrim(player)) between 1 and 16),
  game       text not null check (game in ('daily','quick','survival','race','ref','switch','read','build','match')),
  sys        text not null check (sys in ('5-1','6-2','4-2')),
  score      integer not null check (score between 0 and 100000),
  xp         integer not null default 0 check (xp between 0 and 200),
  day        date,
  check (day is null or game = 'daily')
);

create index if not exists scores_board on public.scores (team, game, sys, created_at);
create index if not exists scores_team_time on public.scores (team, created_at);
-- one ranked daily challenge per player, system and day
create unique index if not exists scores_daily_once on public.scores (team, lower(player), sys, day) where game = 'daily';

alter table public.scores enable row level security;

-- The app may only add rows, and only these columns (no backdated times).
revoke all on public.scores from anon, authenticated;
grant insert (team, player, game, sys, score, xp, day) on public.scores to anon, authenticated;

drop policy if exists "app can add scores" on public.scores;
create policy "app can add scores" on public.scores
  for insert to anon, authenticated
  with check (true);

-- XP per player for one team, optionally since a date.
create or replace function public.board_xp(p_team text, p_since timestamptz default null)
returns table (player text, xp bigint, games bigint)
language sql stable security definer set search_path = ''
as $$
  select min(s.player), sum(s.xp)::bigint, count(*)::bigint
  from public.scores s
  where s.team = p_team
    and (p_since is null or s.created_at >= p_since)
  group by lower(s.player)
  order by 2 desc, 3 desc
  limit 50;
$$;

-- Best score per player in one game for one team and system.
-- p_low = true when lower is better (Rotation race times).
create or replace function public.board_best(
  p_team text, p_game text, p_sys text,
  p_since timestamptz default null, p_day date default null, p_low boolean default false)
returns table (player text, score integer, played_at timestamptz)
language sql stable security definer set search_path = ''
as $$
  select b.player, b.score, b.created_at
  from (
    select distinct on (lower(s.player)) s.player, s.score, s.created_at
    from public.scores s
    where s.team = p_team and s.game = p_game and s.sys = p_sys
      and (p_since is null or s.created_at >= p_since)
      and (p_day is null or s.day = p_day)
    order by lower(s.player), case when p_low then s.score else -s.score end, s.created_at
  ) b
  order by case when p_low then b.score else -b.score end, b.created_at
  limit 50;
$$;

revoke all on function public.board_xp(text, timestamptz) from public;
revoke all on function public.board_best(text, text, text, timestamptz, date, boolean) from public;
grant execute on function public.board_xp(text, timestamptz) to anon, authenticated;
grant execute on function public.board_best(text, text, text, timestamptz, date, boolean) to anon, authenticated;

-- Handy queries for the coach (run them on their own when you need them):
--   Wipe one team's scores at the end of a season:
--     delete from public.scores where team = 'YOUR-TEAM-CODE';
--   Remove one player's scores (for a rude or wrong name):
--     delete from public.scores where team = 'YOUR-TEAM-CODE' and lower(player) = lower('Name');
