---
title: "Optimistic Concurrency Control"
type: concept
tags: [distributed-systems, api]
created: 2026-12-19
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/"]
---

# Optimistic Concurrency Control

Read a value, compute the proposed change, and make the write conditional on the state that informed it. The server checks the condition and writes atomically. A separate client-side check would leave a race before the write.

## Two editors, one object

Alice and Ben both read a Deployment at version 14. Alice changes the image and saves version 15. Ben changes the replica count on his old copy. An unconditional replacement would restore the old image.

With a [[resource-version|Resource Version]] precondition, Ben’s replacement fails with 409. He fetches version 15, checks whether scaling is still appropriate, changes only the replicas and resubmits. Simply copying 15 onto his stale document would defeat the protection.

## Trade-offs

Low contention means little waiting. Under heavy contention, retries waste work. Bound retries and use [[exponential-backoff|Exponential Backoff]]. A version check protects one object and cannot enforce an invariant across several separate writes.

- [[Idempotency]] handles repeated requests. An idempotent PUT can still overwrite somebody else’s edit.
- [[REST API]] clients can express a similar condition with a strong ETag and `If-Match`.
- [[server-side-apply|Server-Side Apply]] detects overlapping field intent. See [[kubernetes-api-concepts|Kubernetes API Concepts]] for choosing a write mechanism.
