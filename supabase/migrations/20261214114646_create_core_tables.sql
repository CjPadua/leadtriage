-- ============================================================
-- LeadTriage core schema v1
-- ============================================================

-- ---------- Enums: the only allowed values for key fields ----------
create type public.lead_status as enum
  ('received', 'scoring', 'scored', 'routed', 'parked', 'failed', 'needs_review');
create type public.lead_tier   as enum ('hot', 'warm', 'cold', 'disqualified');
create type public.program_fit as enum ('group', 'one_to_one', 'none');
create type public.lead_source as enum ('form', 'email');

-- ---------- leads: one row per real person/application ----------
create table public.leads (
  id                uuid primary key default gen_random_uuid(),
  created_at        timestamptz not null default now(),
  source            public.lead_source not null,
  dedupe_key        text not null unique,
  name              text,
  email             text not null,
  phone             text,
  answers           jsonb not null default '{}'::jsonb,
  raw_payload       jsonb not null,
  status            public.lead_status not null default 'received',
  status_updated_at timestamptz not null default now(),
  attempts          int not null default 0 check (attempts >= 0),
  crm_contact_id    text
);
create index leads_status_idx     on public.leads (status, status_updated_at);
create index leads_created_at_idx on public.leads (created_at desc);

-- ---------- lead_scores: one row per scoring run ----------
create table public.lead_scores (
  id             uuid primary key default gen_random_uuid(),
  lead_id        uuid not null references public.leads (id) on delete cascade,
  created_at     timestamptz not null default now(),
  score          int not null check (score between 0 and 100),
  tier           public.lead_tier not null,
  program_fit    public.program_fit not null,
  reasons        text[] not null default '{}',
  red_flags      text[] not null default '{}',
  confidence     numeric(3,2) check (confidence between 0 and 1),
  model          text not null,
  prompt_version text not null,
  input_tokens   int,
  output_tokens  int,
  latency_ms     int
);
create index lead_scores_lead_idx on public.lead_scores (lead_id, created_at desc);

-- ---------- events: timeline of every step ----------
create table public.events (
  id         bigint generated always as identity primary key,
  lead_id    uuid references public.leads (id) on delete cascade,
  created_at timestamptz not null default now(),
  step       text not null,
  ok         boolean not null,
  detail     jsonb not null default '{}'::jsonb
);
create index events_lead_idx on public.events (lead_id, created_at);

-- ---------- failed_runs: the dead-letter queue ----------
create table public.failed_runs (
  id            uuid primary key default gen_random_uuid(),
  lead_id       uuid references public.leads (id) on delete set null,
  created_at    timestamptz not null default now(),
  workflow      text not null,
  node          text,
  error_message text not null,
  execution_url text,
  retry_count   int not null default 0,
  resolved_at   timestamptz
);
create index failed_runs_open_idx on public.failed_runs (created_at desc)
  where resolved_at is null;

-- ---------- Keep status_updated_at honest automatically ----------
create or replace function public.touch_status_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.status is distinct from old.status then
    new.status_updated_at := now();
  end if;
  return new;
end;
$$;

create trigger leads_touch_status
  before update on public.leads
  for each row execute function public.touch_status_updated_at();

-- ---------- Dashboard view: each lead + its latest score ----------
create view public.lead_overview
with (security_invoker = true) as
select
  l.id, l.created_at, l.source, l.name, l.email,
  l.status, l.status_updated_at, l.attempts, l.crm_contact_id,
  s.score, s.tier, s.program_fit, s.reasons, s.red_flags,
  s.confidence, s.prompt_version, s.created_at as scored_at
from public.leads l
left join lateral (
  select * from public.lead_scores ls
  where ls.lead_id = l.id
  order by ls.created_at desc
  limit 1
) s on true;

-- ---------- Row Level Security: locked by default ----------
alter table public.leads       enable row level security;
alter table public.lead_scores enable row level security;
alter table public.events      enable row level security;
alter table public.failed_runs enable row level security;

create policy "signed-in users can read leads"
  on public.leads for select to authenticated using (true);
create policy "signed-in users can read scores"
  on public.lead_scores for select to authenticated using (true);
create policy "signed-in users can read events"
  on public.events for select to authenticated using (true);
create policy "signed-in users can read failed runs"
  on public.failed_runs for select to authenticated using (true);