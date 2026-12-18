---
title: "Server-Side Apply"
type: concept
tags: [api, distributed-systems]
created: 2026-12-19
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/"]
---

# Server-Side Apply

A [[Kubernetes]] client sends a partial declaration of the fields it intends to manage. The API server merges it with the live object and records field management in `metadata.managedFields`. An apply PATCH uses `application/apply-patch+yaml` and a stable `fieldManager` name. It can create a missing object.

## Sharing a Deployment

A release tool declares the image. A scaling controller manages replicas. The release tool can deploy a new image without restating the replica count. If it also declares three replicas while the scaling manager owns a value of eight, apply reports a conflict.

- To leave scaling to the controller, omit replicas from the release declaration.
- To share ownership, apply the same value. A later disagreement can still conflict.
- To deliberately take over, force the conflicting change. The previous manager loses ownership of those fields.

Omitting a previously managed field relinquishes ownership. If nobody else manages it, the field can disappear or revert to its default. Check the result with a dry run when changing the boundary between managers.

## Choosing the conflict policy

[[optimistic-concurrency-control|Optimistic Concurrency Control]] asks whether the input changed since a read. Apply asks who controls the desired value. Repeating an unchanged declaration will not resolve a competing manager’s intent. For an increment based on the live count, use a conditional update.

- [[rest-api-design-best-practices|REST API Design Best Practices]] — PATCH semantics depend on the media type.
- [[kubernetes-api-concepts|Kubernetes API Concepts]] — comparison of write options.
