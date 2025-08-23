-- Advisor 360 PostgreSQL schema (compatible with Supabase)
-- Run this in Supabase SQL Editor

create extension if not exists "uuid-ossp";

do $$ begin
  create type risk_profile as enum ('Conservative','Moderate','Aggressive');
exception when duplicate_object then null; end $$;

do $$ begin
  create type event_type as enum ('birthday','turned50','newChild','premiumDue','jobChange','marriage','retirement','education','property','travel','medical','investment','insurance','birth','graduation','firstJob','childBirth','homePurchase','insurancePurchase','majorIllness','other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type task_status as enum ('pending','completed','overdue');
exception when duplicate_object then null; end $$;

do $$ begin
  create type task_priority as enum ('P0','P1','P2');
exception when duplicate_object then null; end $$;

do $$ begin
  create type goal_type as enum ('retirement','education','house','car','vacation','marriage','other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type touchpoint_type as enum ('meeting','call','email','review','birthday','anniversary','other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type touchpoint_status as enum ('scheduled','completed','cancelled');
exception when duplicate_object then null; end $$;

do $$ begin
  create type tool_type as enum ('risk','hlv','surplus','other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type ebu_status as enum ('followup','closedBySelf','closedByOther','cancelled');
exception when duplicate_object then null; end $$;

do $$ begin
  create type business_opportunity as enum ('newDemat','sip','lumpsum','swp','term','mediclaim','referrals','other','none');
exception when duplicate_object then null; end $$;

create or replace function set_updated_at() returns trigger as $$
begin new.updated_at = now(); return new; end; $$ language plpgsql;

create table if not exists clients (
  id text primary key,
  name text not null,
  age int not null check (age >= 0),
  risk_profile risk_profile not null,
  area text,
  source text,
  sourced_by text,
  hlv numeric,
  mediclaim_need numeric,
  aadhaar_number text,
  pan_number text,
  demat_account_number text,
  sip_amount numeric,
  aum numeric,
  email text,
  phone text,
  address text,
  date_of_birth date,
  newsletter_opt_in boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger clients_set_updated_at before update on clients for each row execute function set_updated_at();

create table if not exists net_worth_points (
  id bigserial primary key,
  client_id text not null references clients(id) on delete cascade,
  period text not null,
  value numeric not null,
  unique (client_id, period)
);
create index if not exists idx_nw_client_period on net_worth_points(client_id, period);

create table if not exists events (
  id text primary key,
  client_id text not null references clients(id) on delete cascade,
  date date not null,
  type event_type not null,
  description text not null,
  created_at timestamptz not null default now()
);
create index if not exists idx_events_client_date on events(client_id, date);

create table if not exists tasks (
  id text primary key,
  client_id text references clients(id) on delete set null,
  title text not null,
  due_date date not null,
  status task_status not null,
  client_name text,
  amount numeric,
  remark text,
  closing_date date,
  business_opportunity text,
  priority task_priority not null default 'P1',
  created_at timestamptz not null default now()
);
create index if not exists idx_tasks_client_due on tasks(client_id, due_date);

create table if not exists insurances (
  id text primary key,
  client_id text not null references clients(id) on delete cascade,
  type text not null,
  policy_number text not null,
  premium numeric not null,
  premium_frequency text not null,
  start_date date not null,
  end_date date not null,
  sum_assured numeric not null,
  company text,
  nominee text,
  created_at timestamptz not null default now(),
  unique(policy_number)
);

create table if not exists goals (
  id text primary key,
  client_id text not null references clients(id) on delete cascade,
  name text not null,
  type goal_type not null,
  target_date date not null,
  target_amount numeric not null,
  current_amount numeric,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists goal_milestones (
  id bigserial primary key,
  goal_id text not null references goals(id) on delete cascade,
  label text not null,
  date date not null,
  amount_needed numeric not null
);
create index if not exists idx_goal_milestones_goal_date on goal_milestones(goal_id, date);

create table if not exists touchpoints (
  id text primary key,
  client_id text not null references clients(id) on delete cascade,
  title text not null,
  date timestamptz not null,
  type touchpoint_type not null,
  notes text,
  status touchpoint_status,
  created_at timestamptz not null default now()
);
create index if not exists idx_touchpoints_client_date on touchpoints(client_id, date);

create table if not exists used_tools (
  id text primary key,
  client_id text not null references clients(id) on delete cascade,
  type tool_type not null,
  date date not null,
  notes text,
  results jsonb,
  created_at timestamptz not null default now()
);
create index if not exists idx_used_tools_client_date on used_tools(client_id, date);

create table if not exists nca (
  id text primary key,
  client_id text not null references clients(id) on delete cascade,
  date date not null,
  amount numeric not null,
  month text,
  process text,
  product_type text,
  task_type text,
  task_description text,
  task_medium text,
  remark text,
  closing_date date,
  due_date date,
  turnaround_time int,
  product text,
  notes text,
  created_at timestamptz not null default now()
);
create index if not exists idx_nca_client_date on nca(client_id, date);

create table if not exists ebu (
  id text primary key,
  client_id text not null references clients(id) on delete cascade,
  date date not null,
  amount numeric not null,
  month text,
  process text,
  task_medium text,
  task_sub_type text,
  task_type text,
  task_description text,
  remark text,
  closing_date date,
  due_date date,
  business_opportunity_opened boolean,
  business_opportunity_type business_opportunity,
  status ebu_status,
  product text,
  notes text,
  created_at timestamptz not null default now()
);
create index if not exists idx_ebu_client_date on ebu(client_id, date);

create table if not exists newsletters (
  id text primary key,
  title text not null,
  date timestamptz not null,
  content text not null,
  sent boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists newsletter_recipients (
  newsletter_id text not null references newsletters(id) on delete cascade,
  client_id text not null references clients(id) on delete cascade,
  primary key (newsletter_id, client_id)
);

create table if not exists portfolios (
  id bigserial primary key,
  client_id text not null unique references clients(id) on delete cascade,
  total_value numeric not null,
  day_change numeric not null,
  day_change_percent numeric not null,
  last_updated timestamptz not null,
  created_at timestamptz not null default now()
);

create table if not exists investments (
  id text primary key,
  portfolio_id bigint not null references portfolios(id) on delete cascade,
  name text not null,
  category text not null,
  value numeric not null,
  units numeric not null,
  day_change numeric not null,
  total_returns numeric not null,
  purchase_date date not null
);
create index if not exists idx_investments_portfolio on investments(portfolio_id);


