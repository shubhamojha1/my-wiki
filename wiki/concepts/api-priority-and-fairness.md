---
title: "API Priority and Fairness"
type: concept
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# API Priority and Fairness

API Priority and Fairness (APF) controls how competing requests use [[kube-apiserver]] capacity. A dashboard that repeatedly lists a large collection can otherwise delay controllers and node agents.

## Why counting requests misses the cost

One two-second list occupies a worker for as long as 1,000 sequential two-millisecond reads. Equal request rates can represent very different loads. APF estimates concurrent work using units called seats. Some requests can require multiple seats.

1. A `FlowSchema` matches attributes such as caller, verb and resource and selects a priority level.
2. A `PriorityLevelConfiguration` governs concurrency and how excess work is handled. Queues can separate competing flows. Configured borrowing can let traffic use spare capacity.
3. A request may proceed, wait or receive HTTP 429 when capacity and queuing limits are reached.

Capacity and permission are separate decisions. A request that receives capacity can still fail authorization or [[admission-control|Admission Control]]. See the [APF reference](https://kubernetes.io/docs/concepts/cluster-administration/flow-control/).

[[kubernetes-apiserver-architecture|Architecture source]]
