alter table public.locations
  add column if not exists session_id uuid;

alter table public.fall_events
  add column if not exists session_id uuid;

alter table public.messages
  add column if not exists session_id uuid;

create index if not exists locations_session_recorded_at_idx
  on public.locations (session_id, recorded_at desc);

create index if not exists fall_events_session_created_at_idx
  on public.fall_events (session_id, created_at desc);

create index if not exists messages_session_created_at_idx
  on public.messages (session_id, created_at desc);
