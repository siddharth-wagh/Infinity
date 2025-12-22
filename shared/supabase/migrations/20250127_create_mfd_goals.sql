-- Create mfd_goals table for MFD personal goals
create table if not exists mfd_goals (
  id text primary key,
  name text not null,
  description text not null,
  category text not null,
  time_to_execute timestamptz not null,
  target_value numeric,
  status text not null default 'pending',
  assigned_mfd_user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  completed_at timestamptz,
  notes text,
  constraint mfd_goals_status_check check (status in ('pending', 'completed'))
);

-- Create index for efficient querying by user and status
create index if not exists idx_mfd_goals_user_status on mfd_goals(assigned_mfd_user_id, status);
create index if not exists idx_mfd_goals_time_to_execute on mfd_goals(time_to_execute);

-- Enable RLS
alter table mfd_goals enable row level security;

-- RLS Policy: Users can only see their own goals
create policy "Users can view their own goals"
  on mfd_goals
  for select
  using (auth.uid() = assigned_mfd_user_id);

-- RLS Policy: Users can insert their own goals
create policy "Users can insert their own goals"
  on mfd_goals
  for insert
  with check (auth.uid() = assigned_mfd_user_id);

-- RLS Policy: Users can update their own goals
create policy "Users can update their own goals"
  on mfd_goals
  for update
  using (auth.uid() = assigned_mfd_user_id)
  with check (auth.uid() = assigned_mfd_user_id);

-- RLS Policy: Users can delete their own goals
create policy "Users can delete their own goals"
  on mfd_goals
  for delete
  using (auth.uid() = assigned_mfd_user_id);

