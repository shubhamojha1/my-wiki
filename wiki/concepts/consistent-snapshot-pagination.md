---
title: "Consistent Snapshot Pagination"
type: concept
tags: [api, rest, pagination, distributed-systems]
created: 2026-12-19
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/"]
---

# Consistent Snapshot Pagination

Every page is a slice of the same point-in-time result. [[cursor-based-pagination|Cursor-Based Pagination]] provides a position to resume from. Snapshot consistency additionally fixes which versions of the records belong in the result.

## A change between pages

At version 120, a collection contains A, B and C. The first page returns A and B. Before the second request, someone deletes C and creates D. A live cursor after B could return D. A snapshot cursor returns C as it existed at 120. Both cursors advanced correctly, but only one reproduces the original collection.

In [[Kubernetes]], send a limit, then repeat the request with each continuation token until the token is empty. The collection [[resource-version|Resource Version]] stays fixed. A [[list-watch-pattern|List-Watch Pattern]] consumer can then replay the deletion of C and addition of D.

## Cost and recovery

The server needs access to old state while clients page. If a token expires, discard partial results and restart when consistency matters. Continuing from a newer snapshot can be reasonable for a browsing interface that tolerates drift.

- [[snapshot-replication|Snapshot Replication]] — a similar need for a coherent baseline before applying later changes.
- [[kubernetes-api-concepts|Kubernetes API Concepts]] — request parameters and recovery cases.
