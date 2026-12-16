create extension if not exists pgcrypto;

create table if not exists public.shared_trips (
  trip_id uuid primary key default gen_random_uuid(),
  share_token text not null unique,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.shared_trips enable row level security;
revoke all on public.shared_trips from anon, authenticated;

create or replace function public.create_shared_trip()
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare v_id uuid; v_token text;
begin
  v_token := encode(gen_random_bytes(24), 'hex');
  insert into public.shared_trips(share_token,payload)
  values(v_token,jsonb_build_object('expenses','[]'::jsonb,'checks','{}'::jsonb))
  returning trip_id into v_id;
  return jsonb_build_object('trip_id',v_id,'share_token',v_token);
end; $$;

create or replace function public.read_shared_trip(p_trip_id uuid,p_share_token text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare v_payload jsonb;
begin
  select payload into v_payload from public.shared_trips
  where trip_id=p_trip_id and share_token=p_share_token;
  if not found then raise exception 'Invalid shared link'; end if;
  return v_payload;
end; $$;

create or replace function public.write_shared_trip(p_trip_id uuid,p_share_token text,p_payload jsonb)
returns boolean language plpgsql security definer set search_path = public as $$
begin
  update public.shared_trips set payload=p_payload,updated_at=now()
  where trip_id=p_trip_id and share_token=p_share_token;
  if not found then raise exception 'Invalid shared link'; end if;
  return true;
end; $$;

revoke all on function public.create_shared_trip() from public;
revoke all on function public.read_shared_trip(uuid,text) from public;
revoke all on function public.write_shared_trip(uuid,text,jsonb) from public;
grant execute on function public.create_shared_trip() to anon,authenticated;
grant execute on function public.read_shared_trip(uuid,text) to anon,authenticated;
grant execute on function public.write_shared_trip(uuid,text,jsonb) to anon,authenticated;
