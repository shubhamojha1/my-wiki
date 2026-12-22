---
title: "Admission Control"
type: concept
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# Admission Control

Admission runs inside [[kube-apiserver]] for applicable operations after authentication and authorization. It can evaluate the proposed object and, on update, the existing object. Ordinary reads bypass admission.

## Why permission alone is insufficient

Alice has permission to patch Deployments in production. Her organization limits each Deployment to 100 replicas. The URL and verb tell the authorizer what Alice wants to operate on. The proposed object reveals whether she requested five replicas or 500.

| Check | Example |
|---|---|
| Authorization | May Alice patch Deployments in this namespace? |
| Mutating admission | Add the team's ownership label. |
| Resource strategy | Preserve observed status and reject a negative replica count. |
| Validating admission | Reject a final count above the company's limit. |

The limit is illustrative. A built-in example is Pod Security Admission, which enforces configured Pod Security Standards. Validating after mutation matters because a mutator can change the value being evaluated.

A schema for [[custom-resource-definitions|CustomResourceDefinitions]] can express structural constraints. Admission can impose policies specific to a cluster.

[[kubernetes-apiserver-architecture|Architecture source]]
