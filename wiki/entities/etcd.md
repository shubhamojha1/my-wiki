---
title: "etcd"
type: entity
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# etcd

etcd is the distributed key-value store that backs ordinary [[Kubernetes]] API resources. Clients usually interact through [[kube-apiserver]], which adds type handling, permissions and resource rules.

## One revision, two uses

A key's modification revision identifies its last write. For an etcd-backed object the API exposes that information through [[resource-version|Resource Version]]. The store can compare the expected modification revision and write in a single transaction. This supports [[optimistic-concurrency-control|Optimistic Concurrency Control]] even when two API server replicas race.

The store's overall revision can advance as other keys change. A Deployment last modified at 120 can still be current at 150. The [[watch-cache|Watch Cache]] needs evidence that it has processed changes through 150, even if that Deployment retained its old value.

## Boundaries

A watch can resume from retained history. Once required history expires, a new snapshot restores current state but cannot recover every past transition. An extension served through [[api-aggregation|API Aggregation]] can choose a different backend.

[[kubernetes-apiserver-architecture|Architecture source]] · [[list-watch-pattern|List-Watch Pattern]]
