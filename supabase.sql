-- Cristian's Brain · ejecutar UNA vez en Supabase > SQL Editor (mismo proyecto que Economía Familiar)
create table if not exists public.brain_estado(
  user_id uuid not null references auth.users(id) on delete cascade,
  clave text not null, datos jsonb not null default '{}'::jsonb,
  actualizado_en timestamptz not null default now(),
  primary key(user_id,clave));
create table if not exists public.brain_recordatorios(
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  titulo text not null, detalle text, area text, estado text not null default 'en_seguimiento',
  fecha date, hecho boolean not null default false, origen text,
  creado_en timestamptz not null default now());
create table if not exists public.brain_habitos(
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  nombre text not null, objetivo numeric not null default 1, unidad text);
create table if not exists public.brain_habitos_registro(
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  habito_id uuid not null references public.brain_habitos(id) on delete cascade,
  fecha date not null, cantidad numeric not null default 0,
  unique(user_id,habito_id,fecha));
-- Mis Finanzas normalizado (la app guarda además la copia completa en brain_estado)
create table if not exists public.brain_mf_movimientos(
  id text not null, user_id uuid not null references auth.users(id) on delete cascade,
  fecha date, importe numeric, categoria text, cuenta text, nota text, datos jsonb,
  primary key(user_id,id));
alter table public.brain_estado enable row level security;
alter table public.brain_recordatorios enable row level security;
alter table public.brain_habitos enable row level security;
alter table public.brain_habitos_registro enable row level security;
alter table public.brain_mf_movimientos enable row level security;
do $$ declare t text; begin
  foreach t in array array['brain_estado','brain_recordatorios','brain_habitos','brain_habitos_registro','brain_mf_movimientos'] loop
    execute format('drop policy if exists "solo mi usuario" on public.%I',t);
    execute format('create policy "solo mi usuario" on public.%I for all using (auth.uid()=user_id) with check (auth.uid()=user_id)',t);
  end loop; end $$;
