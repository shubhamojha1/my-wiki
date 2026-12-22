---
title: "CustomResourceDefinitions"
type: concept
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# CustomResourceDefinitions

A CustomResourceDefinition (CRD) tells [[Kubernetes]] how to expose a new resource type. It specifies a group, names, namespace scope, versions and schema. The extensions server in [[kube-apiserver]] dynamically serves the resource once the definition is established.

## Three objects to distinguish

| Piece | Payment database example |
|---|---|
| Definition | A CRD registers the namespaced kind PostgresCluster and requires a positive replica count. |
| Instance | A developer creates payment-db with three requested replicas. |
| Controller | A program observes payment-db and manages the workloads, storage and Services required to run it. |

The instance can be stored in [[etcd]] with no controller running. In that case the API can show a perfectly valid request for three database replicas while no database processes exist.

A schema can validate and default fields. [[admission-control|Admission Control]] can apply further policy. Choose [[api-aggregation|API Aggregation]] when the provider needs its own serving logic or storage backend.

[[kubernetes-apiserver-architecture|Architecture source]]
