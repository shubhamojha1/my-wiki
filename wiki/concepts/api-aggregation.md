---
title: "API Aggregation"
type: concept
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# API Aggregation

The aggregation layer in [[kube-apiserver]] can proxy requests for an API group and version to a separate server. The client uses the familiar Kubernetes endpoint while the provider chooses how to compute and store results.

## Example with live metrics

An `APIService` registers a group and version such as `metrics.k8s.io/v1beta1` with a backing Service. The aggregator watches registrations, resolves the Service and forwards matching requests.

```text
kubectl top pods → aggregator → Metrics Server → current measurements
```

If Metrics Server is unavailable, metrics requests can fail while ordinary Pod reads continue. Check the registration, backing Service and extension server when only one remote group fails.

## Choosing an extension

Prefer [[custom-resource-definitions|CustomResourceDefinitions]] when a schema and standard Kubernetes operations fit. Aggregation supports computed responses, custom operations and alternative storage. The team running the extension also owns the availability of that API.

[[kubernetes-apiserver-architecture|Architecture source]]
