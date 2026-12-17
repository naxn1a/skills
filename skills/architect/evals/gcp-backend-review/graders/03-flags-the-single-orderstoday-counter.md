---
type: llm
focus: trace
weight: 1
---

Flags the single orders_today counter document as a write hot spot at 25 orders/s given Firestore's per-document write rate, and proposes a fix such as a sharded or aggregated counter.
