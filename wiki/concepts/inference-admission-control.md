---
title: "Inference Admission Control"
type: concept
tags: [llm-inference, distributed-systems]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Inference Admission Control

One 100,000-token prompt costs ten times the prompt work of one hundred 100-token requests at equal cost per token. Extend the [[distributed-rate-limiter|distributed rate limiter]] with separate input, output, concurrent stream and active [[kv-cache|KV]] limits.

## Three decisions

1. **Quota.** Count rendered input, cap output and reserve the maximum allowed spend for a strict budget. Reconcile unused quota at completion.
2. **Capacity.** Let the worker allocate blocks incrementally and retain room for active streams. Bound queue age, defer background jobs and reject infeasible deadlines.
3. **Fairness.** Track weighted input and output work divided by each tenant’s service weight. Prefer eligible tenants with less accumulated service. Cap idle credit and account separately for long-lived memory occupancy.

Before streaming, use 429 for quota exhaustion and 503 for service exhaustion. Bound retries and add jitter. [[admission-control|Kubernetes admission]] evaluates changes to API objects. The decision here concerns whether a live generation can run.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
