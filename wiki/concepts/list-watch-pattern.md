---
title: "List-Watch Pattern"
type: concept
tags: [distributed-systems, api]
created: 2026-12-19
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/"]
---

# List-Watch Pattern

A client builds a local copy of a collection, then subscribes to changes after the point that copy represents. The server must retain enough history to bridge the time between the read and the subscription.

## Why the handoff matters

A router lists endpoints A and B. B disappears before the router subscribes. A stream that starts at connection time would leave B in rotation indefinitely. Starting from the list’s [[resource-version|Resource Version]] replays the deletion. Keep the same namespace and filters on both requests.

1. Finish the list, using [[consistent-snapshot-pagination|Consistent Snapshot Pagination]] if necessary.
2. Apply events by key. Advance the checkpoint only after updating the local copy.
3. On disconnect, resume from the checkpoint. If history expired, replace the local copy with a new snapshot. Merely adding the new entries would leave B behind.

Controllers can queue changed keys and reconcile against current state. Repeating that work safely depends on [[Idempotency]]. A relist can reconstruct current membership but cannot establish how many transitions occurred.

## Related

- [[service-discovery|Service Discovery]] — routing to current members.
- [[ZooKeeper]] — another way to observe configuration changes. Check each system’s subscription and replay guarantees.
- [[kubernetes-api-concepts|Kubernetes API Concepts]] — bookmarks, streaming lists and expired history.
