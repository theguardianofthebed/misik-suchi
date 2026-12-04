-- 임준원의 미식 수치 · Supabase 테이블 설정
-- Supabase 대시보드 → SQL Editor → New query 에 전체를 붙여 넣고 Run

create table if not exists public.meals (
  id          text primary key default gen_random_uuid()::text,
  score       numeric(2,1) not null check (score >= 0 and score <= 5),
  restaurant  text not null check (char_length(restaurant) between 1 and 60),
  menu        text not null default '' check (char_length(menu) <= 80),
  reason      text not null default '' check (char_length(reason) <= 600),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

alter table public.meals enable row level security;

drop policy if exists "meals read"   on public.meals;
drop policy if exists "meals insert" on public.meals;
drop policy if exists "meals update" on public.meals;
drop policy if exists "meals delete" on public.meals;
create policy "meals read"   on public.meals for select to anon, authenticated using (true);
create policy "meals insert" on public.meals for insert to anon, authenticated with check (true);
create policy "meals update" on public.meals for update to anon, authenticated using (true) with check (true);
create policy "meals delete" on public.meals for delete to anon, authenticated using (true);

grant select, insert, update, delete on public.meals to anon, authenticated;

-- 실시간 동기화 켜기
do $$ begin
  alter publication supabase_realtime add table public.meals;
exception when duplicate_object then null; end $$;
