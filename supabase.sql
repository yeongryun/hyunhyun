-- 결혼 총 비용 계산기: 공유 즐겨찾기
-- Supabase 대시보드 > SQL Editor 에 붙여넣고 Run

-- 1) 웨딩홀 ⭐ (브라우저(익명 사용자)당 홀 1개에 1번)
create table if not exists public.hall_stars (
  hall_key   text not null check (char_length(hall_key) <= 120),
  user_id    uuid not null default auth.uid() references auth.users on delete cascade,
  created_at timestamptz not null default now(),
  primary key (hall_key, user_id)
);

-- 2) 계산 시나리오
create table if not exists public.scenarios (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(name) between 1 and 40),
  state      jsonb not null check (pg_column_size(state) <= 8000),
  user_id    uuid not null default auth.uid() references auth.users on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.hall_stars enable row level security;
alter table public.scenarios  enable row level security;

-- 누구나 조회, 로그인(익명 포함) 사용자는 본인 명의로만 추가, 본인 것만 삭제
create policy "stars read"   on public.hall_stars for select using (true);
create policy "stars insert" on public.hall_stars for insert to authenticated with check (user_id = auth.uid());
create policy "stars delete" on public.hall_stars for delete to authenticated using (user_id = auth.uid());

create policy "scen read"    on public.scenarios for select using (true);
create policy "scen insert"  on public.scenarios for insert to authenticated with check (user_id = auth.uid());
create policy "scen delete"  on public.scenarios for delete to authenticated using (user_id = auth.uid());
