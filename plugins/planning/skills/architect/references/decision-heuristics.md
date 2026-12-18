# Decision heuristics

Default positions for common architecture decisions, and the conditions that flip them. A default is where to start when nothing in the requirements argues otherwise. It is not a rule. When you deviate, name the requirement that justifies it.

Product names are examples, not endorsements. Check current limits, pricing, and features `[unverified]` before relying on them.

## Contents
1. Monolith vs services
2. Relational vs NoSQL
3. Sync vs async
4. Queue vs event log
5. Build vs buy
6. Compute: serverless vs containers vs VMs
7. Kubernetes
8. Caching
9. Single region vs multi-region
10. Consistency
11. API style
12. Search
13. Multi-tenancy
14. Analytics and reporting
15. LLM features

## 1. Monolith vs services
- **Default:** a modular monolith with clear internal boundaries, one deployable, one database.
- **Flip when:** several teams need to deploy independently and coordination is the bottleneck; a component has a very different scaling, availability, security, or runtime profile; or a boundary is already stable and well understood.
- **Watch out:** a "distributed monolith" (services that must deploy together); network calls replacing function calls (latency, partial failure); shared databases between services; the ops cost of each extra service. Extract services along proven boundaries, one at a time.

## 2. Relational vs NoSQL
- **Default:** a managed relational database (e.g. PostgreSQL or MySQL). Transactions, joins, constraints, and ad-hoc queries cover most business systems, and indexes, read replicas, and partitioning carry them a long way.
- **Flip when:** access patterns are known, simple (key-value or single-partition queries), and at a scale or write rate that a single primary can't serve; the data is naturally schemaless documents with no cross-document invariants; or a specific model fits clearly better (time series, graph traversal, wide-column analytics).
- **Watch out:** key-value and wide-column stores need access patterns designed up front, and adding a new query later can mean a new index or a data migration. You lose multi-entity transactions and joins, so invariants move into application code.

## 3. Sync vs async
- **Default:** synchronous request/response for user-facing reads and for writes where the user needs the result immediately.
- **Flip to async (queue) when:** work is slow, can be retried, can finish later, or arrives in spikes that should be smoothed; or the producer shouldn't depend on the consumer being up.
- **Watch out:** delivery is usually at-least-once, so consumers must be idempotent; ordering is not guaranteed unless designed for; poison messages need a dead-letter queue and alerting; failures become invisible without queue-depth and age monitoring; the user may need a status they can poll or be notified about.

## 4. Queue vs event log
- **Default:** a managed work queue (e.g. SQS, Cloud Tasks, or RabbitMQ via a hosted service); a job table in the existing database is often enough at low volume for distributing tasks to workers.
- **Flip to an event log (e.g. Kafka, Kinesis, Pub/Sub with retention) when:** several independent consumers need the same events; consumers must replay history; per-key ordering matters; or throughput is high and sustained.
- **Watch out:** an event log is a bigger operational commitment (partitions, retention, consumer lag, schema evolution). Managed offerings reduce, but don't remove, that cost.

## 5. Build vs buy
- **Default:** buy or use a managed service for capabilities that don't differentiate the business (identity and login, payments, email and SMS delivery, monitoring, feature flags).
- **Build when:** it is core to what makes the product different; no vendor meets a hard requirement (residency, latency, compliance, integration); or at the projected scale the vendor's cost clearly exceeds building and running it, including people.
- **Watch out:** integration and migration effort; lock-in and data export; vendor viability; pricing that scales with a metric you'll grow fast in. Define an exit plan for one-way-door vendors.

## 6. Compute: serverless vs containers vs VMs
- **Default:** whichever managed option the team already operates well. Without a preference: serverless functions for event-driven, spiky, or low steady load; a managed container service for steady web and API workloads.
- **Flip to VMs when:** special hardware, licensing tied to hosts, or software that can't be containerized.
- **Watch out (serverless):** cold starts, execution time and payload limits, connection limits to relational databases, cost at high steady load, local testing. Limits differ by provider `[unverified]`.
- **Watch out (containers):** someone owns images, patching, scaling policy, and capacity.

## 7. Kubernetes
- **Default:** don't introduce it unless the team already runs it well or there are many services with needs a simpler platform can't meet. A managed container service or PaaS covers most workloads with far less ops.
- **Flip when:** many services and teams need a common platform; portability across clouds or on-premises is a real requirement; or workloads need its scheduling and extensibility.
- **Watch out:** cluster upgrades, networking, security policies, and the platform team it implies.

## 8. Caching
- **Default:** no cache until measurement shows a need. Fix queries and indexes first.
- **Add when:** read-heavy access to data that tolerates some staleness; an expensive computation repeats; or a slow downstream needs shielding.
- **Watch out:** invalidation and staleness; thundering herd when hot keys expire; the cache becoming load-bearing (the database can't survive a cold cache); a second copy of data with its own consistency and security concerns.

## 9. Single region vs multi-region
- **Default:** one region, multiple availability zones, tested backups to another region. 99.99% does not by itself require multi-region; see estimation.md §4 for when a regional outage is worth insuring against.
- **Flip when:** RTO/RPO can't be met by restoring into another region; users across continents need lower latency than one region gives; or regulation requires data in specific regions.
- **Watch out:** active-active needs conflict resolution or partitioned ownership of data; cost roughly doubles or more; failover must be practiced or it won't work when needed. Active-passive is usually the first step.

## 10. Consistency
- **Default:** strong consistency for money, inventory, permissions, and anything where a stale read causes a wrong irreversible action.
- **Eventual consistency is fine for:** feeds, counters, analytics, search indexes, notifications, as long as the user experience tolerates the delay.
- **Watch out:** distributed transactions across services are hard. Prefer one owner per invariant; use the outbox pattern and sagas with compensation when a workflow spans services.

## 11. API style
- **Default:** REST/JSON over HTTPS for public and partner APIs; it's the widest-supported option.
- **gRPC** for internal service-to-service calls with high throughput or strict contracts.
- **GraphQL** when many different clients need different shapes of the same data and the team can handle its caching, authorization, and query-cost concerns.
- **Webhooks or events** for notifying external systems; sign payloads and make receivers idempotent.
- **Watch out:** versioning and backward compatibility are one-way doors once external consumers exist.

## 12. Search
- **Default:** the database's built-in full-text search and indexes.
- **Flip to a dedicated search engine when:** relevance tuning, facets, typo tolerance, multiple languages, or search volume exceed what the database does well.
- **Watch out:** a second datastore to keep in sync (and to secure), reindexing strategy.

## 13. Multi-tenancy
- **Default:** shared infrastructure and schema with a tenant ID on every row, enforced at the data-access layer (or with row-level security).
- **Flip to schema- or database-per-tenant, or dedicated stacks, when:** large customers demand isolation contractually; compliance or residency differs per tenant; noisy neighbors can't be controlled otherwise.
- **Watch out:** the cost of running many isolated stacks; cross-tenant leaks from a single missing filter (test for it).

## 14. Analytics and reporting
- **Default:** don't run heavy analytics on the transactional primary. Start with a read replica; move to a data warehouse with scheduled or change-data-capture loads when queries or data volume grow.
- **Watch out:** personal data copied into analytics systems must follow the same classification and retention rules.

## 15. LLM features
- **Default:** call a hosted model through its API; ground answers with retrieval over your own data (RAG) before considering fine-tuning; build an evaluation set before optimizing prompts or models.
- **Flip to self-hosted or fine-tuned models when:** data can't leave your environment, cost at sustained volume clearly favors it, or latency or customization needs can't be met otherwise.
- **Watch out:** non-deterministic output needs evaluation and guardrails; prompt injection from retrieved or user content; personal data sent to the provider; per-token cost at scale; model and pricing changes `[unverified]`.
