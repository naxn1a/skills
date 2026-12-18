# Estimation

Back-of-envelope math for capacity, availability, latency, and cost. The goal is the right order of magnitude and the dominant driver, not false precision.

Rules:
- Show every input with its label (`[verified]`, `[assumption]`, `[estimate]`, `[unverified]`) and the arithmetic, so the user can redo it with real numbers.
- Round aggressively, but say which way. Give ranges when an input is uncertain.
- Name the input the result is most sensitive to. That's the one to measure first.

## Contents
1. Time and traffic
2. Storage and bandwidth
3. Concurrency (Little's Law)
4. Availability
5. Latency reference
6. Throughput per node
7. Cost
8. Effort and timeline
9. Worked example

## 1. Time and traffic

| Quantity | Value |
|---|---|
| Seconds per day | 86,400 (≈ 10⁵) |
| Seconds per month (30.44 days) | ≈ 2.63 million |
| Seconds per year | ≈ 31.6 million |
| 1 million requests/day | ≈ 11.6 requests/s average |
| 100 million requests/day | ≈ 1,160 requests/s average |

- **Requests/s from users**: daily active users × actions per user per day × requests per action ÷ 86,400.
- **Peak**: average × peak factor. The peak factor depends on the traffic pattern (business hours, a single country's time zone, campaigns, batch jobs). 2–10× is a common range for consumer traffic, but it's an `[assumption]` unless the user has metrics. Flash sales, ticket drops, and push notifications can be far higher; ask.
- **Bound demand by physical capacity** when the business has one (seats, chairs, stock, staff, trucks). It is often the best sanity check on a traffic or volume assumption, and it tells you whether a stated number means users or transactions.
- Split **reads vs writes**. They scale differently (reads: replicas and caches; writes: partitioning).

## 2. Storage and bandwidth

- **Storage** = records per day × bytes per record × retention days × replication factor × (1 + overhead for indexes, metadata, and free space).
  - Overhead for indexes and storage engine layout is often substantial (tens of percent or more). Mark it `[assumption]`.
  - Count backups and snapshots separately; they are often a multiple of live data.
- **Bandwidth** = requests/s × average payload size. Do it for ingress and egress separately: egress is usually what's billed.
- **Cache working set**: the fraction of data that serves most reads (often a small "hot" subset), × item size. If it fits in memory on one node, caching is cheap.

## 3. Concurrency (Little's Law)

**In-flight requests = arrival rate × time each request spends in the system.**

- 2,000 requests/s × 0.05 s = 100 concurrent requests.
- Use it to size connection pools, worker counts, and thread pools, and to see what happens when a dependency slows down: if latency goes from 50 ms to 2 s at the same arrival rate, concurrency goes from 100 to 4,000, which is how a slow dependency exhausts pools and cascades. That's why timeouts and back-pressure matter.
- It describes steady state. A pool is only exhausted if each waiting request holds a pooled resource (thread, DB connection, socket, memory limit); name which one before using it as an argument.

## 4. Availability

Downtime allowed by an availability target (365.25-day year):

| Target | Per year | Per month |
|---|---|---|
| 99% | ≈ 3.65 days | ≈ 7.3 hours |
| 99.5% | ≈ 43.8 hours | ≈ 3.65 hours |
| 99.9% | ≈ 8.77 hours | ≈ 43.8 minutes |
| 99.95% | ≈ 4.38 hours | ≈ 21.9 minutes |
| 99.99% | ≈ 52.6 minutes | ≈ 4.4 minutes |
| 99.999% | ≈ 5.3 minutes | ≈ 26 seconds |

- **Dependencies in series** (every request needs all of them): multiply. Three dependencies at 99.9% each → 0.999³ ≈ 99.7%. A system can't be more available than its hard dependencies allow unless it degrades gracefully without them.
- **Which number to multiply.** A vendor SLA is the level below which the vendor pays credits. It is neither a floor nor a forecast: vendors can miss it, and their definition of "unavailable" is usually narrower than your users' (often whole-endpoint or region failures, excluding partial errors and slowness). Use the product of SLAs only as a contractual reference: if it is below your target, your vendors have not promised what you are about to promise. For an expected figure, build downtime from failure modes (how often each fails × how long until recovery, failovers, deploys) and measured uptime where it exists. Use the SLA of the exact tier you recommend; tiers of one service often differ.
- **Redundancy in parallel**: 1 − Π(1 − aᵢ) is a ceiling. Two independent 99% replicas → 1 − 0.01² = 99.99%, but failures are rarely independent (same region, deploy, or bug), and redundancy only helps as much as failover does. If detection plus switchover takes 1–2 minutes, every failure still costs that: at 99.99% (≈4.4 min/month) two failovers use most of the month's budget. The failover mechanism is itself a series component.
- **99.99% can be designed for in one region across AZs** (automated failover, safe deploys, graceful degradation of non-critical dependencies). Its yearly budget is 52.6 minutes, so a single multi-hour regional incident spends it. Whether to insure against that with multi-region (roughly double the cost and far more complexity) is a decision about region-level RTO and the cost of downtime, not an automatic consequence of the target.
- **Deploys and changes** are a common cause of downtime. Count deploy frequency × downtime per deploy against the budget.
- **Each extra nine** usually means another layer of redundancy, automation for failover, and faster detection and response. Ask whether the business loses enough per minute of downtime to pay for it.
- **RPO** (how much data loss is acceptable) and **RTO** (how long recovery may take) drive backup frequency, replication mode, and whether a standby must be warm or hot. Get them as numbers.

## 5. Latency reference

Orders of magnitude only. Real values depend on hardware, cloud, region, and load; mark any you rely on as `[estimate]` and measure before committing.

| Operation | Order of magnitude |
|---|---|
| Main memory reference | ~100 ns |
| SSD random read | ~10s–100s µs |
| Round trip within one datacenter or availability zone | ~0.1–1 ms |
| Round trip across availability zones in one region | ~sub-ms to a few ms (varies by provider and region; measure) |
| Spinning disk seek | ~ms |
| Round trip across a continent | ~10s of ms |
| Round trip between continents | ~100+ ms |

- A new TLS connection adds handshake round trips on top of the network round trip. Connection reuse matters for cross-region calls.
- A user-facing request that makes N sequential calls to another region pays N round trips. Count them.
- p99 is what users feel under load. A fan-out to many backends makes the request's latency the slowest of them.

## 6. Throughput per node

Throughput figures for a single database, broker, or app server vary by orders of magnitude with query shape, payload size, indexes, hardware, and configuration. **Don't state a per-node number as fact.** Either:
- cite the vendor's documented limit for a managed service (`[verified: doc]` or `[unverified]`), or
- give it as an `[assumption]` and recommend a load test with a realistic workload before it becomes a one-way door.

A useful heuristic, not a fact: a well-indexed single primary relational database with read replicas goes much further than teams expect, and many "we need to scale" problems turn out to be a missing index, an N+1 query, or no caching of an obviously cacheable read.

## 7. Cost

**Monthly cost = Σ (unit price × monthly usage)** for each component, plus the people to run it.

- Unit prices change and differ by region, tier, and commitment. Check the provider's pricing page or calculator; otherwise mark prices `[unverified]` and give a range.
- Commonly forgotten line items: data egress to the internet, cross-AZ and cross-region traffic, NAT gateway processing, load balancers, log and metric ingestion and retention, backups and snapshots, idle non-production environments, support plans, licenses.
- **Costs outside the cloud bill**: device connectivity (cellular data, SIMs), SMS and messaging fees, third-party licenses, developer time to build and maintain, and on-call. These can exceed the cloud bill; give each a rough figure or list it under Not checked.
- **People cost**: each system someone must patch, upgrade, monitor, and be on call for has an ongoing cost in engineer time. For small teams this often dominates the cloud bill. Compare managed vs self-hosted on total cost, not the invoice.
- State the dominant cost driver (e.g. "≈70% of the cost is egress") and the lever that moves it most.
- Present cost as a range with assumptions, not a single precise figure.
- Write each total as a one-line formula with its counts ("$1,146 × 2 CU × 3 years = $6,876"), so it can be redone and checked. Use the same horizon and basis for every option.
- **Compare options on total cost over the decision's horizon** (usually 1–3 years): build effort (person-months × loaded cost per person, `[assumption]` if the user gave no rate) + run cost + people to operate. Do it for every option, not only the recommended one; the build cost of a custom option is often what makes buying cheaper.
- If an option's cost is unknown (a vendor quote, a license), don't reject it on that basis. Name the quote needed and make getting it a step before the decision.

## 8. Effort and timeline

Delivery estimates are the numbers executives repeat most, so treat them like any other estimate:
- Break the work into 5–10 pieces, give each a range in person-weeks, and sum them. Add integration, testing, data migration, and rollout explicitly; they are usually what's missing.
- Divide by the capacity actually available, not headcount: support, on-call, and other work take a share. State that share as an `[assumption]`.
- Give a range and name the piece with the widest range; that's the one a spike should shrink first.
- Integrations with systems you don't control (legacy APIs, vendors, government systems) carry the most schedule risk. Put them first.
- A team new to a technology (cloud, a framework, a vendor) needs ramp-up time; add it as its own line.
- Add contingency (20–30% is common for work with unknowns) and say what it covers. Compare the high end, with contingency, against capacity and the deadline.
- Name a re-estimate gate ("after the spike in week 3") and the fallback if the estimate grows (cut scope, move the date, add people).
- Without a breakdown, a timeline is `[assumption: judgment]`, not `[estimate]`.

## 9. Worked example

> 200k daily active users `[assumption]`, 20 API calls each per day `[assumption]`, peak factor 5× `[assumption]`, 80% reads `[assumption]`, 2 KB per write `[assumption]`, keep 1 year.

- Requests/s: 200,000 × 20 ÷ 86,400 ≈ 46 average → ≈ 230 at peak `[estimate]`.
- Writes/s at peak: 230 × 20% ≈ 46 `[estimate]`.
- Write volume: 200,000 × 20 × 20% × 2 KB ≈ 1.6 GB/day → ≈ 580 GB/year before indexes and replicas `[estimate]`.
- Conclusion: a single managed relational database with one replica handles this comfortably; sharding, a separate NoSQL store, or a message broker would add cost and complexity with no requirement driving them. Revisit if writes approach the measured limit of the primary or data exceeds what restores within the RTO.
