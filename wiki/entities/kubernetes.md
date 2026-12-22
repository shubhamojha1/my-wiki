---
title: "Kubernetes"
type: entity
tags: [distributed-systems, api, networking]
created: 2026-12-19
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/", "https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# Kubernetes

Kubernetes orchestrates containerized workloads. Clients submit objects to an API server. Controllers observe objects and act to bring actual state toward the desired state. For example, a Deployment can specify three replicas even while only two are ready.

## Following a controller through the wiki

- **Read** — [[REST API]] conventions give each collection and named object an address. [[consistent-snapshot-pagination|Consistent Snapshot Pagination]] lets a controller load a large collection in pieces.
- **Observe** — The [[list-watch-pattern|List-Watch Pattern]] uses a [[resource-version|Resource Version]] to connect the initial read to later changes. A client tracking endpoints for [[service-discovery|Service Discovery]] can update its routing view this way.
- **Write** — [[optimistic-concurrency-control|Optimistic Concurrency Control]] detects a stale replacement. [[server-side-apply|Server-Side Apply]] tracks which manager is responsible for which fields.

## Project documentation

- [[kubernetes-apiserver-architecture|apiserver Architecture]] — how [[kube-apiserver]] serves built-in resources and extensions, checks requests and distributes updates from [[etcd]].
- [[kubernetes-api-server-architecture-explained|Scaling a payment service]] — why a successful write can leave two Pods pending.

- [[kubernetes-api-concepts|Kubernetes API Concepts]] — worked example of a Pod dashboard, from its first request to recovery after a lost connection.
