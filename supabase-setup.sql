-- NexoraHost: ejecutar en Supabase > SQL Editor.
-- Crea una tabla para los registros de servidores y limita el acceso a su propietario.
create table if not exists public.servers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 40),
  plan text not null default 'dirt' check (plan in ('dirt')),
  game text not null default 'minecraft',
  created_at timestamptz not null default now()
);

alter table public.servers enable row level security;

drop policy if exists "Users can view their own servers" on public.servers;
create policy "Users can view their own servers"
on public.servers for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can create their own servers" on public.servers;
create policy "Users can create their own servers"
on public.servers for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can delete their own servers" on public.servers;
create policy "Users can delete their own servers"
on public.servers for delete
to authenticated
using (auth.uid() = user_id);

create index if not exists servers_user_created_idx
on public.servers (user_id, created_at desc);

grant select, insert, delete on public.servers to authenticated;
