# Phase playbook

Pick the phase from evidence, not ambition: whether real users rely on it, whether they would miss it, how fast it is growing, how big the team is, and whether the market rewards being first. Design the current phase in detail; give the next phase as triggers only.

These ideas draw on Elon Musk's five-step engineering process, growth hacking (Sean Ellis), Blitzscaling (Reid Hoffman and Chris Yeh), "do things that don't scale" (Paul Graham), and lessons from PayPal's founders (Peter Thiel's *Zero to One*, Max Levchin's fraud work). Use them as reasoning tools, not slogans: name the principle only when it changes the design.

## Contents

1. How to tell the phase
2. The five steps, in every phase
3. Phase 0 — test the idea
4. Phase 1 — MVP to product-market fit
5. Phase 2 — growth after fit
6. Phase 3 — scale, and when to blitzscale
7. Phase 4 — mature
8. What never waits

## 1. How to tell the phase

| Evidence | Phase |
|---|---|
| No users yet, or the need itself is unproven | 0 — test the idea |
| Users exist, but retention is weak or fewer than ~40% would be "very disappointed" without it | 1 — MVP to fit |
| Fit is shown (retention flattens, users come back unprompted, the 40% test passes) and growth is the question | 2 — growth |
| Growth is limited by operations, reliability, or the team, not by demand | 3 — scale |
| Growth is steady and the work is cost, reliability, compliance, or replacing old systems | 4 — mature |

If the user didn't say, state the phase you assume and what would move it. A big company launching a new product is in Phase 0 or 1 for that product: phase belongs to the product, not the company. A migration of a running system is Phase 4 for the old system, even if the new one is small.

## 2. The five steps, in every phase

Musk's order, applied to the design:

1. **Make the requirements less dumb.** Each requirement has a named person who asked for it, not a department. Question it, especially when it came from someone smart, because those are questioned least.
2. **Delete parts and steps.** If you don't end up adding back about 10% of what you deleted, you didn't delete enough.
3. **Simplify** what is left.
4. **Accelerate the cycle time**: how fast the team can go from idea to change in front of users (deploy frequency, lead time, rollback). Speed here compounds into every later decision.
5. **Automate** last. Automating a step that should have been deleted is the costliest mistake.

Legal, security, money-movement, and personal-data requirements are never deleted; question how they're met, not whether.

## 3. Phase 0 — test the idea

- **Goal:** evidence that people want this badly enough to use or pay, in days or a few weeks.
- **Who pays:** test the side that pays (or must change how it works) first; in a two-sided product that is often the supplier, not the user.
- **Architecture:** usually no custom system. A landing page, a form, a payment link, a LINE group or spreadsheet, people doing the work by hand (a "concierge" or "Wizard of Oz" test). Build only what the test cannot run without.
- **Measure:** sign-ups or deposits per visitor, how many come back, what they asked for that you didn't offer.
- **Move to Phase 1 when:** a defined number of real users or payments in a defined time, set before the test starts. Set the kill criterion at the same time: the result and date that mean stop or change the idea.
- **Answer size:** a test plan the founder can start this week, not a design document.

## 4. Phase 1 — MVP to product-market fit

- **Goal:** win a small, specific group first (PayPal started with eBay sellers), until they would be upset to lose it. Ship before it feels ready; a first version you're proud of shipped too late.
- **Architecture:** one deployable app, one database, managed services, boring proven tools the team already knows. Optimize for cycle time: deploy many times a day, roll back in minutes. Do things that don't scale: people do matching, onboarding, payouts, and support by hand, and each manual step has an owner, hours per week, and a trigger to automate.
- **Measure:** retention by cohort, the 40% "very disappointed" survey, the one action that shows value (a booking kept, a job completed), and where users drop off.
- **Move to Phase 2 when:** retention curves flatten above zero and the survey passes, not when a date arrives or funding closes. If they haven't by an agreed date, change the product or the target group rather than adding features or scale.

## 5. Phase 2 — growth after fit

- **Goal:** find the repeatable channel and build growth into the product.
- **Architecture:** product-led growth loops designed in, not bolted on: referral and invite flows (PayPal paid new users and referrers a cash bonus), sharing that brings the next user, an event tracking pipeline, feature flags and A/B testing so experiments ship weekly. Automate the manual steps that have become the bottleneck, in order of hours spent.
- **Measure:** one North Star metric that tracks value delivered, the funnel (acquisition, activation, retention, referral, revenue), cost to acquire a customer against what a customer is worth, and experiment win rate.
- **Move to Phase 3 when:** operations, reliability, or the team is what stops growth, shown by a measured number (queue backlog, incident rate, hours of manual work, deploy collisions).

## 6. Phase 3 — scale, and when to blitzscale

- **Goal:** remove the limits on growth: operational scalability, distribution, and the team.
- **Architecture:** split only where a measured limit forces it (a hot path, a team that blocks another team, a data store at its ceiling). Add capacity before it is needed, reliability targets that match revenue at risk, and on-call that a growing team can carry.
- **Blitzscale only when the market rewards it.** Choosing speed over efficiency, even at high cost and with some chaos, is right when the market is winner-take-most (network effects, scale economies, switching costs) and a well-funded rival is racing for it. Then: buy capacity and managed services instead of building, accept known inefficiencies, let small fires burn while fixing the ones that threaten customers or money. When the market is local, fragmented, or regulated (a clinic chain, a school), there is no prize for being first at all costs: grow at the speed the business can absorb. In a contested marketplace, supply usually decides the race: lock in supply (exclusive or preferred terms with sellers, partners, inspectors) in the contested areas and defend the home base before spreading thin, and steer everything by one North Star metric.
- **Measure:** the limiter you are removing, cost per unit of growth, incident rate and recovery time, time for a new engineer to ship.
- **Move to Phase 4 when:** growth is steady and efficiency now matters more than speed.

## 7. Phase 4 — mature

- **Goal:** efficiency, reliability, and safe change of systems people depend on.
- **Architecture:** cost optimization, SLOs, disaster recovery tested on a schedule, paying down the debt that earlier phases took on knowingly, migrations done in reversible phases.
- **Measure:** cost per transaction, SLO attainment, change failure rate, the number of manual operations left.

## 8. What never waits

In every phase, even Phase 0: security of credentials and personal data, legal duties, money movement and fraud controls (PayPal nearly died of fraud before Levchin's team built controls), the one risk that could sink the business, and one-way doors (data model, identifiers, tenant boundaries, public API). Moving fast never means shipping these half-done.
