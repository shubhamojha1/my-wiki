---
title: "kube-apiserver"
type: entity
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# kube-apiserver

The [[Kubernetes]] API server accepts requests from people, controllers and node agents. It authenticates clients, controls access, routes operations and makes changes observable. Built-in resource writes normally reach [[etcd]]. An aggregated API may answer from an entirely different system.

## Two chains to distinguish

The HTTP handler chain applies shared checks such as [[api-priority-and-fairness|API Priority and Fairness]] and authorization. The server delegation chain determines which implementation handles the path. [[api-aggregation|API Aggregation]] can proxy to an external server. Built-in APIs and [[custom-resource-definitions|CustomResourceDefinitions]] can be served locally.

## Following a Deployment update

The endpoint constructs the proposed object. [[admission-control|Admission Control]] and resource-specific rules govern the change. A successful write becomes observable through the [[watch-cache|Watch Cache]]. Controllers subsequently update ReplicaSets, Pods and status.

When a request succeeds but the workload remains unchanged, compare the recorded spec with observed status and inspect the responsible controller.

[[kubernetes-apiserver-architecture|Architecture source]] · [[kubernetes-api-server-architecture-explained|End-to-end walkthrough]]
