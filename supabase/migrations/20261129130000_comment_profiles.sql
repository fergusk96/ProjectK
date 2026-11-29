-- Harmless schema change used to verify the staging deploy pipeline can write.
comment on table public.profiles is
  'Public profile for each Supabase Auth user, including anonymous players. Owned by the game backend.';
