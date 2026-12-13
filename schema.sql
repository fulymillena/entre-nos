-- Entre nós — estrutura do banco no Supabase
-- Rode este arquivo inteiro em: Supabase > SQL Editor > New query > Run.

-- 1) Quem pode usar o app (vocês dois). Só membros leem e escrevem dados.
create table if not exists public.membros (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nome text not null
);

-- 2) Todos os dados do app ficam aqui, um registro por item:
--    config/casa, lancamentos/<id>, regras/<id>, logs/<id>, extras/<id>
create table if not exists public.docs (
  path text primary key,
  col text not null,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid(),
  dono uuid references auth.users(id) on delete cascade  -- preenchido = registro pessoal, só o dono vê
);
create index if not exists docs_col_idx on public.docs (col);

-- Atualiza a data de alteração sozinho
create or replace function public.docs_touch() returns trigger language plpgsql as $$
begin new.updated_at := now(); new.updated_by := auth.uid(); return new; end $$;
drop trigger if exists docs_touch on public.docs;
create trigger docs_touch before insert or update on public.docs for each row execute function public.docs_touch();

-- 3) Segurança: liga as regras de acesso (RLS)
alter table public.membros enable row level security;
alter table public.docs enable row level security;

create or replace function public.eh_membro() returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.membros where user_id = auth.uid());
$$;

drop policy if exists "membro ve a propria linha" on public.membros;
create policy "membro ve a propria linha" on public.membros for select using (user_id = auth.uid());

drop policy if exists "membros leem" on public.docs;
drop policy if exists "membros inserem" on public.docs;
drop policy if exists "membros alteram" on public.docs;
drop policy if exists "membros apagam" on public.docs;
create policy "membros leem"    on public.docs for select using (public.eh_membro() and (dono is null or dono = auth.uid()));
create policy "membros inserem" on public.docs for insert with check (public.eh_membro() and (dono is null or dono = auth.uid()));
create policy "membros alteram" on public.docs for update using (public.eh_membro() and (dono is null or dono = auth.uid())) with check (public.eh_membro() and (dono is null or dono = auth.uid()));
create policy "membros apagam"  on public.docs for delete using (public.eh_membro() and (dono is null or dono = auth.uid()));

-- 4) Tempo real: o que um salva aparece na hora para o outro
alter table public.docs replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

-- 5) DEPOIS de criar os dois usuários em Authentication > Users,
--    troque os e-mails abaixo e rode só este trecho:
-- insert into public.membros (user_id, nome)
-- select id, 'Mi'  from auth.users where email = 'EMAIL_DA_MI'
-- union all
-- select id, 'Léo' from auth.users where email = 'EMAIL_DO_LEO';
