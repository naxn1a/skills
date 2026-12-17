---
tags: [skill-creator]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Can you review our checkout architecture? Business wants 99.99% availability for checkout.

Current setup:
- Web/API: Node.js containers on ECS Fargate, 2 tasks, all in ap-southeast-1a
- Database: single RDS PostgreSQL instance (no Multi-AZ), daily automated snapshot
- Sessions and cart: self-managed Redis on one EC2 instance, no persistence
- Payment: we call a third-party payment gateway synchronously during checkout; their published SLA is 99.9%
- Inventory: checkout calls our inventory service (also single-AZ) over HTTP with no timeout set
- Deploys: manual, via the AWS console, about twice a week
