# Discovery and review checklist

A checklist for you, not a questionnaire for the user. Pick the 3–5 questions whose answers would change the design; cover the rest with labeled assumptions.

## Contents
1. Discovery questions by area
2. Turning vague requirements into numbers
3. Architecture review checklist

## 1. Discovery questions by area

One line per area; expand only where the answer could change the design.

- **Business**: the problem, for whom, the success metric; deadline and budget (build and monthly run); who decides, operates, and pays; what's out of scope.
- **Functional**: the 2–3 critical flows and their actors (including staff and back-office, not only end users); integrations, their owners, protocols, limits, and SLAs; who reads what, how often, how fresh.
- **Scale**: users (total, daily, concurrent), requests/s average and peak, traffic shape (business hours, campaigns, batch), data volume and 12–24 month growth, the largest tenant; any physical capacity that bounds demand (seats, chairs, stock, staff).
- **Performance**: p50/p99 latency per critical path and where users are; batch throughput and acceptable delay.
- **Availability and recovery**: target, cost of an hour down, RPO and RTO as numbers, maintenance windows, acceptable degraded modes.
- **Data**: source of truth per entity, consistency needs (money, inventory, permissions usually strong), retention and deletion, audit, classification (personal, payment, health), residency; how records match across systems (e.g. online accounts to legacy IDs).
- **Security and compliance**: which regulations apply, and any mandatory roles or registrations they create (e.g. whether a data protection officer is required: ask counsel, thresholds vary by law) (e.g. PDPA in Thailand, GDPR, PCI DSS, HIPAA, SOC 2, sector regulators) — confirm with the user, don't assume; authn/authz, tenant isolation; the threats that matter most (fraud, leaks, abuse, insiders).
- **Team and operations**: size, skills, what they've run in production; existing cloud, contracts, credits, CI/CD, observability; who is on call and whether 24/7.
- **Constraints**: mandated vendors, on-premises, licensing, procurement lead times, systems that can't change.

Example of a legal point framed for counsel: "PDPA s.26: does a healthcare exception cover appointment reminders, or is explicit consent needed?"

## 2. Turning vague requirements into numbers

| They say | Ask or assume |
|---|---|
| "Must scale" | To what: users, requests/s, data size, by when? |
| "Fast" | Which operation, p99 under what load, measured where? |
| "Always available" / "no downtime" | Which target (99.9%? 99.99%?), and what an hour of downtime costs. Show the downtime table and the cost of each nine. |
| "No data loss" | RPO in seconds or minutes, and whether that justifies synchronous replication cost and latency. |
| "Secure" | Which data, which threats, which regulations. |
| "Real-time" | Milliseconds, seconds, or minutes? Most "real-time" business needs are seconds. |
| "Cheap" | A monthly budget number, and whether it includes people. |

## 3. Architecture review checklist

Walk the main request paths and data paths end to end. For each finding, state the failure or cost, the evidence, and the smallest fix.

**Reliability**
- Every runtime dependency on the critical user path, including easy-to-forget ones: identity provider or OTP sender, DNS, CDN/WAF, secrets store, third-party APIs and scripts. Each belongs in the failure-mode table and the availability math.
- What users experience when each dependency is slow or down, and the degraded mode (read-only, queue and retry, manual fallback).
- Single points of failure (one instance, one AZ, one region, one person who knows how it works).
- Timeouts on every remote call; retries with backoff and jitter, and only on idempotent operations or with idempotency keys. A timeout on a payment or other side-effecting call creates an unknown outcome: record the intent first (e.g. a pending order) and reconcile.
- Back-pressure and limits: bounded queues, rate limits, load shedding. What happens at 2× and 10× peak?
- Backups exist **and restores have been tested** within the RTO.
- Client behavior during managed-service failover: do connection pools drop dead connections and re-resolve DNS? Test it with a forced failover under load.
- The SLI behind any availability target: exact numerator and denominator, and which failures are excluded (card declines and other user-caused errors are not downtime).

**Scalability and performance**
- Stateful components that block horizontal scaling (sessions in memory, local files).
- Hot partitions or keys, unbounded fan-out, N+1 query patterns, chatty cross-service calls.
- Tables, queues, or logs that grow without limit or retention.
- Synchronous work in the request path that could be async.

**Data**
- One clear owner and source of truth per entity; no two services writing the same table.
- Consistency model fits the business (no eventual consistency on balances without compensation).
- Schema evolution and migration strategy; zero-downtime migrations if availability demands it.
- Dual writes without a transaction or outbox pattern (silent inconsistency).

**Security**
- Cost-attack vectors on any metered channel (SMS/OTP pumping, paid APIs, LLM calls): per-user and per-IP limits, a spend cap, and an alert.
- Trust boundaries drawn; authn/authz enforced at each, not only at the edge.
- Least-privilege identities for services; no long-lived shared credentials; secrets in a secrets manager.
- Encryption in transit and at rest; key management ownership.
- Tenant isolation tested; personal data minimized and its flows known.
- Audit logs for sensitive actions; logs free of secrets and unneeded personal data.

**Operability**
- Before a known peak (sales season, launch): connection pooling, autoscaling limits, a tested restore, and a change freeze on the critical path.
- Metrics for the request path (rate, errors, duration) and resources (utilization, saturation, errors); SLO-based alerts that page only on user impact.
- Distributed tracing or correlation IDs across services.
- Deploys are automated, incremental, and can be rolled back quickly; config and infrastructure in code.
- Runbooks for the likely incidents; clear on-call ownership.

**Cost**
- Overprovisioned or idle resources, non-production environments running 24/7.
- Egress, cross-AZ traffic, NAT, and log volume (frequent surprise line items).
- Managed vs self-hosted choices evaluated on total cost including people.

**Evolvability**
- Coupling: can one part change and deploy without coordinating with others?
- API versioning and backward compatibility for external consumers.
- Boundaries that match team ownership.
- Components with no requirement behind them (remove).
