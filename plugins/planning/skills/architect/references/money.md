# Money: payments, unit economics, cost and benefit

Read this when money flows through the product (payments, payouts, a per-transaction fee, a marketplace) or someone asks whether it will work as a business.

## Payment provider checklist

For each payment method you recommend, check on the provider's own docs and price list:

- refunds and voids: possible through the API, by hand, or not at all; time limits
- settlement timing and the cash-flow gap it creates
- minimum and maximum amounts
- fees, including payout or transfer fees and VAT on fees
- chargebacks and disputes: who bears them, how evidence is submitted
- whether fees may be passed on to the customer
- tax documents the flow requires: receipts, e-invoices, withholding on payouts
- whether collecting and paying out on others' behalf needs a license

**If you steer users to a cheaper method, re-check its refund rules.** A cheap method that cannot be refunded needs a designed refund path (bank transfer, two-person approval, a reconciliation record) before it becomes the default.

Take fees from the published price list, not sample values in API docs or tutorials.

## Unit economics

Per transaction, at launch and at the growth target: revenue (commission or price) minus payment and payout fees minus the staff time the transaction needs. Show how staff headcount grows with volume. People, fees, and supply usually limit growth before servers do. In Phase 2 and later, set cost to acquire a customer against what a customer is worth.

## Cost and benefit

- **Biggest cost line:** name the largest recurring cost (often payment fees, messaging, or staff time, not servers) and price at least one cheaper way to meet the same need; say what it gives up.
- **Benefit:** estimate what the change earns or saves, on margin rather than revenue, against a baseline: the current rate (no-show rate, hours spent, error rate) and what is already done to address it. With no baseline, give the formula and say which number to measure first. Never present revenue recovered as profit.
