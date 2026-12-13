# LeadTriage

AI lead qualification that doesn't drop leads.

Scores every inbound lead with an LLM in under 60 seconds, routes hot leads
to the CRM and Slack, and guarantees no lead is lost, with retries,
a dead-letter queue, alerts and a tested, evaluated pipeline.

**Status:** in progress (M1: foundations)

## Stack
n8n (self-hosted) · Supabase · Claude · GoHighLevel · Next.js

## Repo layout
| Folder | What's in it |
| --- | --- |
| `infra/` | Docker Compose for n8n + Postgres + Caddy |
| `n8n/` | Exported workflows |
| `supabase/` | Database migrations |
| `lib/` | Decision logic + unit tests, prompts |
| `evals/` | LLM eval set and results |
| `tests/` | Integration tests and failure-injection mock server |
| `dashboard/` | Next.js dashboard |
| `docs/` | Brief, diagram, case study, test report |