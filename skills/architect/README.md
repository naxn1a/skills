# architect

A senior Solutions Architect: turns requirements into a justified architecture, with the math, the trade-offs, one clear recommendation, and honest labels on what is verified, estimated, or assumed.

## What it does

1. **Ground** — reads the existing code, docs, or IaC first, restates the problem in one or two sentences, and re-adds the numbers you gave it (tables, percentages) before building on them.
2. **Discover** — asks only the 3–5 questions that would change which option wins (scale, latency, availability, compliance, team, budget) and labels everything else as an assumption. Turns "scalable" and "fast" into numbers. Pushes back on costly requirements with "not yet, and here's what would change that".
3. **Quantify** — back-of-envelope math for traffic, storage, concurrency, availability, cost over 1–3 years per option (build + run + people, including costs outside the cloud bill such as connectivity and on-call), and delivery effort. Every total has a one-line formula you can redo, on the same horizon for every option. It weighs cost against benefit (on margin, against today's baseline), names the biggest cost line (often payment fees or staff time, not servers) and prices a cheaper way to meet it, and when money flows through the product it shows the unit economics per transaction and how staff headcount grows with volume.
4. **Decide** — first questions each requirement and deletes what the numbers don't need (then simplifies, shortens cycle time, and automates last). Then 2–3 genuinely different options including the simplest viable one, each priced in its leanest workable form and compared on criteria from your requirements, then one recommendation with its trade-off, whether it's a one-way door, the conditions that would change the answer (including what happens if a requirement it assumed is dropped), and the cheapest way to settle it with evidence. Options are also compared on speed of change: how fast the team can ship the next feature and how much upkeep it carries.
5. **Phase** — names the product's phase from evidence (0 test the idea, 1 MVP to product-market fit, 2 growth, 3 scale, 4 mature) and designs for that phase only, using Musk's five steps (question requirements, delete, simplify, shorten cycle time, automate last), "do things that don't scale", growth loops after fit, and blitzscaling only when the market rewards being first. The first release reaches real users within weeks, starts with a week 1–2 test with real users or data, does work by hand where a person can handle the first ~200 cases, and lists 3–5 product measures. What is never cut (security, personal data, money and fraud, one-way doors) holds in every phase. The next phase is given as measured triggers in a few lines, with an offer to detail it. Answer size follows the phase: a test plan in chat for an idea, a lean design doc for any Phase 1 product, even inside a large company, a full design doc from growth onward. Every week 1–2 test has a pass bar and a kill criterion set in advance.
6. **De-risk** — top risks, failure modes, the platform limits the design approaches and what keeps it within them, the riskiest assumption and the cheapest test for it, a phased rollout or migration plan, and operations and security.
7. **Deliver** — a decision brief in chat (400–600 words) for focused questions; a design doc file sized to its reader (with a Mermaid diagram) plus a short chat note for full designs; ADRs for one-way-door decisions. Summaries are plain language with hedges in words; labels stay in the body.

It also reviews existing architectures: findings by impact, each with evidence and the smallest fix, and a verdict.

### Truthfulness rules

Every load-bearing claim carries a label chosen by how a reader would check it: `[verified: url]` (a primary source opened this session, for the same product, tier, and region), `[user]`, `[estimate]` (math shown next to it), `[assumption]` (about the user's situation, checked by asking or measuring), or `[unverified]` (an outside fact not checked, with where to check). The few prices, limits, feature statuses, and SLAs the decision turns on are checked against official sources when tools allow, including whether a vendor feature it relies on is the one the source describes and whether it is being retired; prices come from the vendor's published price list, not sample values in API docs; facts carry an as-of date. Legal points are framed as questions for counsel. Before sending, it traces every summary number to the body, compares the bad ends of ranges (effort vs capacity, cost vs budget), and ends with a **Not checked:** line of at most five items. "It depends" is always followed by what it depends on and a pick.

Replies are in your language (Thai in, Thai out), with technical terms in English.

## When it triggers

- `/architect` (in Claude Code: `/pskills:architect`)
- Requests to design or architect a system, service, platform, data pipeline, or integration; choose a stack, database, cloud service, or build vs buy; estimate capacity, availability, or cloud cost; plan a migration or DR; review an architecture; or write a design doc or ADR. Thai phrasing works too ("ออกแบบระบบ", "วาง architecture", "เลือก stack").

It does not trigger for writing or debugging code, bug-focused code review, "is this change necessary" second opinions (use `scrutinize`), or decision meetings with notes (use `meeting`).

## References

- `references/discovery-and-review.md` — discovery questions by area, vague-to-numeric requirements, architecture review checklist.
- `references/estimation.md` — traffic and physical-capacity bounds, storage, Little's Law, availability (downtime per nine, what an SLA does and doesn't promise, failover cost), latency orders of magnitude, cost per option, effort with ramp-up and contingency, a worked example.
- `references/decision-heuristics.md` — default positions and what flips them for 15 common decisions.
- `references/templates.md` — design doc and ADR templates.
- `references/phases.md` — phase playbook: how to tell the phase, Musk's five steps, goal, architecture, measures and triggers per phase, and when to blitzscale.
- `references/money.md` — payment provider checklist, unit economics, cost against benefit.

## Evals

`evals/` holds test cases in the `claude plugin eval` layout (one folder per case, with `prompt.md`, `case.yaml`, and `graders/`). Three cases cover the phases: `idea-stage-court-booking` (Phase 0, solo founder), `thai-clinic-booking-design` (Phase 1 product in an established company), and `post-pmf-car-marketplace-blitz` (post-fit growth in a contested market).
