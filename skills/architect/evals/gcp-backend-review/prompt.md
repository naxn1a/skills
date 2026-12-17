---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, WebFetch, WebSearch]
---

Can you review this before we commit to it? Our CTO wrote it last week.

## Mobile backend v2
- Users: 150k MAU, ~25k DAU, peak 300 req/s (from current metrics)
- Build: GitHub Actions → push images to Container Registry (gcr.io) → Cloud Run (3 services, min instances 2 each)
- Data: Firestore (native mode) for user profiles and orders, plus a global `orders_today` counter document incremented on every order (~40k orders/day, peaks of 25 orders/s during flash sales)
- Cloud SQL for PostgreSQL (db-custom-4-16, HA) for reporting, synced nightly from Firestore
- Requirement: 99.99% availability
- Region: single region, asia-southeast1
- Monthly cost:

| Item | Cost |
|---|---|
| Cloud Run | $310 |
| Firestore | $420 |
| Cloud SQL HA | $560 |
| Egress & misc | $150 |
| **Total** | **$1,240** |

- Plan: we'll put the 99.99% availability commitment into our enterprise customer contracts next quarter.
