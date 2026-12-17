---
type: llm
focus: trace
weight: 1
---

Decouples the slow, unreliable HIS from the booking path with an explicit mechanism (queue, outbox, sync job, local copy, or circuit breaker) instead of calling it synchronously per booking
