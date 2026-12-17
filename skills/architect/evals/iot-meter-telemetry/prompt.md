---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, WebFetch, WebSearch]
---

We make smart electricity meters. 20,000 meters are deployed across Vietnam and Thailand today and we expect 60,000 by the end of next year. Each meter sends a ~300-byte reading every 15 seconds over MQTT. Ops wants a live view of the last hour per meter and an alert within 1 minute when a meter goes silent. Finance needs monthly per-meter consumption for billing, kept for 7 years. We're on AWS (ap-southeast-1), a team of 4 backend devs with no dedicated ops person. Design the ingestion and storage architecture and write the design doc. Don't ask me questions, just go.
