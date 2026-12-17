---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

We're a 4-person team running a Django monolith on AWS (ECS + RDS Postgres). We process about 300 orders a day, maybe 3x that during holiday sales. Our new CTO wants to split order processing into microservices connected by Kafka (MSK) "so we're ready to scale". Is that the right call? I need to give him an answer this week.
