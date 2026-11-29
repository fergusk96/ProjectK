-- Public profile for every Supabase Auth user (including anonymous players).
-- The game backend reads/writes this over JDBC; the browser never queries it directly.

create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

-- RLS on with no policies: blocks the public Data API (anon/authenticated keys).
-- The backend connects as the postgres role, which bypasses RLS.
alter table public.profiles enable row level security;

-- Create a profile row automatically whenever a user signs up.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, new.raw_user_meta_data ->> 'display_name');
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
