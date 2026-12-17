---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

We're a 6-person startup building a B2B HR & payroll SaaS for SMEs in Thailand and Vietnam. We have 12 pilot customers (20–300 employees each) on a single Rails + Postgres app with a tenant_id column on every table. Two enterprise prospects (8,000 and 15,000 employees) say they need "full data isolation", and one of them wants its data hosted in Vietnam. Can you design the target multi-tenant architecture for us?
