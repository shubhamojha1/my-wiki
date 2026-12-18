---
title: "Resource Version"
type: concept
tags: [api, distributed-systems]
created: 2026-12-19
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/"]
---

# Resource Version

In [[Kubernetes]], `metadata.resourceVersion` is a string identifying a point in the history of an object or collection. Its meaning depends on where it appears.

| Location | Question it answers | Example |
|---|---|---|
| Object metadata | When did this object last change? | Pod cart at `93` |
| List metadata | How fresh is this view of the set? | All matching Pods as of `120` |
| Watch event | How far has the consumer progressed after applying this event? | Change at `121` |

An empty list still has a checkpoint. Taking the maximum item version would fail for that list and could miss the fact that a deletion already occurred. Use the collection version for the [[list-watch-pattern|List-Watch Pattern]] and the individual object version for [[optimistic-concurrency-control|Optimistic Concurrency Control]].

## Comparing versions

Pass values back unchanged. Where ordering is guaranteed (including conformant Kubernetes 1.35+ resources), compare decimal integers only within the same API group and resource type, even across namespaces. Lexical sorting puts `100` before `93`. A difference of seven does not imply seven edits to that Pod. For APIs without ordering guarantees, rely on equality.

## Related

- [[data-replication|Data Replication]] — a consumer checkpoint describes progress, while a replica may still lag behind.
- [[kubernetes-api-concepts|Kubernetes API Concepts]] — how GET, LIST and WATCH interpret a requested version.
