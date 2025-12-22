-- Sync status table for Google Drive/Sheets integration
create table if not exists public.sync_status (
  id text primary key,
  spreadsheet_id text,
  last_sync_at timestamptz,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Trigger to keep updated_at fresh
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_sync_status_updated on public.sync_status;
create trigger trg_sync_status_updated
before update on public.sync_status
for each row execute procedure public.set_updated_at();

-- RLS
alter table public.sync_status enable row level security;
do $$
begin
  if not exists (
    select 1 from pg_policies where schemaname = 'public' and tablename = 'sync_status' and policyname = 'allow_authenticated_rw'
  ) then
    create policy allow_authenticated_rw on public.sync_status
      for all
      to authenticated
      using (true)
      with check (true);
  end if;
end $$;





















