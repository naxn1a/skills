# Templates

Write headings and content in the user's language; keep technical terms in English. Drop any section that has nothing to say for this design instead of filling it with placeholders. Keep labels (`[verified: …]`, `[user]`, `[estimate]`, `[assumption]`, `[unverified]`) on load-bearing claims in the body.

Size the doc to its reader. The summary must stand alone for an executive who reads nothing else; if executives are the main readers, it should fit on one page. Keep the main body under ~150 lines. Sections 2–4 hold only what the reader needs to judge the options; don't repeat the summary or the prompt back. Each headline number appears once in the summary and once in the body section that owns it; its arithmetic lives in the appendix. Don't restate it elsewhere.

## Design doc

~~~markdown
# <System or feature>: architecture design

- Status: draft | in review | accepted
- Date: YYYY-MM-DD
- Decision owner: <name or role, if known>

## 1. Summary
<5–8 lines, plain language, no bracket labels (hedge in words instead): the problem, the recommendation, its main trade-off, cost range, timeline range, the biggest risk, and one line of key assumptions.>

Decisions needed: <decision — who — by when>

## 2. Context and goals
<What exists today, what's wrong or missing, why now.>
- Goals: <measurable outcomes>
- Non-goals: <what this design deliberately does not cover>

## 3. Requirements
Functional: <the critical flows>

| Non-functional | Target | Source |
|---|---|---|
| Peak load | <n req/s> | [assumption] / [user] |
| Latency (critical path) | p99 < <n> ms | |
| Availability (and how it is measured) | <n>% | |
| RPO / RTO | <n> / <n> | |
| Data volume (12–24 months) | <n> | [estimate] |
| Compliance | <PDPA, PCI DSS, …> | [user] |

## 4. Assumptions and constraints

| Item | Label | If wrong | How to check |
|---|---|---|---|

## 5. Options and comparison
<One short paragraph per option: how it works, what it gives up. Include the simplest viable option and, where relevant, buying instead of building.>

| Criterion (from this problem's requirements) | A | B | C |
|---|---|---|---|
| Cost over 1–3 years (build + run + people) | | | |

## 6. Recommended architecture
<Why this option, for this context.>

```mermaid
flowchart LR
  ...
```

| Component | Responsibility | Requirement it serves |
|---|---|---|

Data: <key entities, source of truth, consistency, retention>.
Key flows: <the 1–3 critical paths, step by step>.

## 7. Reliability, security, and operations
- Critical-path dependencies and failure modes: <dependency → what users experience → degraded mode>
- Security: <trust boundaries, authn/authz, secrets, encryption, data classification, abuse of metered channels>
- Observability and alerting: <the signals that matter>
- Deploy and rollback; backup and restore (tested how often)
- Limits we design around: <service → limit approached → what happens when exceeded → what keeps it in bounds>

## 8. Cost and effort
<Monthly run cost range by component and its dominant driver; delivery effort range with contingency, against team capacity (see estimation.md §8). Each total with its one-line formula and counts; longer arithmetic in the appendix.>
- Biggest cost line: <item → cheaper way to meet the same need → what it gives up>
- Unit economics (when money flows through the product, see money.md): <per transaction at launch and at target; how headcount grows with volume>

## 9. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|

Riskiest assumption: <which one>, test it by <cheapest experiment> before <which one-way door>.

## 10. Rollout or migration plan
<Phases, each usable and reversible. For migrations: data movement (including existing records at cut-over), coexistence, rollback, cut-over, decommission.>

## 11. Phase plan and open questions
- Phase now: <0 test the idea / 1 MVP to fit / 2 growth / 3 scale / 4 mature → the evidence for it>
- First release: <smallest version real users can rely on; when real users first use it (aim: weeks); the week 1–2 test with real users or data>
- By hand first: <component → who does it by hand, hours/week, volume that needs a hire, trigger to automate>
- Learn: <3–5 product measures → how measured → decision each informs>
- Never cut: <security, personal data and legal duties, money and fraud controls, the risk that could sink the business, one-way doors that apply here>
- Next phase (a few lines; detail on request): <measured trigger from real use> → <what changes>
- Prepared now: <cheap choices today that keep the next phase from being a rewrite>
- <question> — <who answers it / what to find out>

Not checked: <at most five unverified items that would change the recommendation or a headline number>
Facts as of: <date; vendor and legal facts checked this session>

## Appendix
<Estimates with arithmetic, detailed failure-mode tables, sequence diagrams, effort breakdown.>
~~~

## ADR

One decision per ADR. Number sequentially if the repo already has ADRs (follow its numbering and folder).

```markdown
# ADR-<n>: <decision in a short phrase>

- Status: proposed | accepted | superseded by ADR-<m>
- Date: YYYY-MM-DD

## Context
<The forces at play: requirements, constraints, what's known and assumed (labeled).>

## Decision
<What we will do, stated plainly.>

## Options considered
- <Option> — <why chosen / why not>

## Consequences
- Positive: …
- Negative / accepted trade-offs: …
- One-way or two-way door: <which, and what reversing it would take>

## Revisit when
- <condition that would make this decision wrong>
```
