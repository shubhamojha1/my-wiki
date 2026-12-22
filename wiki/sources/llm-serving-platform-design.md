---
title: "LLM Serving Platform Design"
type: source
tags: [llm-inference, system-design-practice]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# LLM Serving Platform Design

The 27-section practice document closes with a Heimdall routing lab and a one-minute interview answer.

## What should the service optimize?

A tenant sends a prompt and an output cap. Two requests can cost very different amounts even when they arrive together. Count successful completions that meet both first-token and streaming deadlines per GPU-dollar. Report rejections, cancellations and interruptions alongside [[inference-goodput|goodput]] so dropping slow requests stays visible.

Start with a token-aware router and replicated [[vllm|vLLM]] workers. Keep [[prefill-and-decode|prefill and decode]] together so each stream keeps its state local. Give interactive, long-context and batch work separate queues and objectives. Dedicate hardware when queue isolation proves insufficient.

## Follow one request

1. Authenticate, bind the tenant’s [[idempotency-key|idempotency key]] to a request fingerprint and pin a model revision. Render its chat template before counting tokens. A 131,072-token combined limit leaves no generation room for a full 131,072-token prompt.
2. Apply [[inference-admission-control|tenant and capacity limits]]. Use [[token-aware-routing|token-aware routing]] to reserve one ready replica. Send a logical request ID, a unique attempt ID, a deadline and a cancellation handle.
3. Reuse compatible [[prefix-caching|cached prefixes]]. Run prompt chunks alongside active streams using [[continuous-batching|continuous batching]]. Grow the [[kv-cache|KV cache]] in blocks through [[paged-attention|PagedAttention]].
4. Stream server-sent events through an unbuffered gateway. Bound each reader’s queue. Cancel a persistently slow reader so one connection cannot block a shared iteration. On completion or disconnect, stop scheduling, release references and reconcile usage.

## Size the fleet

The source assumes a sustained 1,000 requests/s averaging 1,000 input and 250 output tokens. That means 1 million prompt tokens/s before reuse and 250,000 generated tokens/s. At a separately assumed **mean** duration of 10.46 seconds, Little’s law gives 10,460 in flight, including queued work that has no GPU state yet.

| Constraint | Worked estimate | What must be measured |
|---|---|---|
| Memory | Four 80 GB GPUs less 140 GB BF16 weights and 40 GB runtime leave 140 GB. At 320 KiB/token that holds 427,246 positions, or three full 128K sequences. | Free blocks on the tightest rank after warm-up |
| Latency | At an assumed 8 qualifying requests/s per four-GPU group, 125 groups meet demand. Adding 25% gives 157 groups or 628 GPUs. | Mixed arrivals, context lengths and tail latency at each [[inference-parallelism|parallelism]] setting |
| Resilience | Three zones with 63 groups each leave 126 after one zone fails. That requires 756 GPUs before further margins. | Feasible placement and surviving capacity by model |
| Cost | At a hypothetical $3/GPU-hour, 628 GPUs cost $1,356,480 for 30 days. | Actual billed hours, useful output, network and host costs |

The historical NIM example uses FP8 and 5,000/500 input/output tokens. Going from 100 to 250 concurrent requests raises throughput from 1,378 to 1,488 tokens/s while first-token time rises from 1,313 to 11,284 ms. Those results illustrate saturation. They do not establish the BF16 fleet estimate.

## Operate and recover

A [[kubernetes|Kubernetes]] controller reconciles a model deployment defined via [[custom-resource-definitions|a custom resource]]. Stage immutable weights on local NVMe, initialize every rank, warm kernels and run representative inference before advertising readiness. At 5 GB/s a cold 140 GB download alone takes 28 seconds. Keep warm capacity for shorter bursts. Canary new revisions in separate cache namespaces and drain old streams on their pinned versions.

Scale from uncached arrivals, expected output, oldest wait, KV growth and ready groups. Clearing 120,000 queued prompt tokens in 30 seconds takes 4,000 extra tokens/s. Account for replicas already warming. A controller outage should leave healthy workers serving. A failed tensor-parallel rank withdraws its entire group.

Before visible output, fence the old attempt and retry within the deadline. After visible output, signal interruption. Transparent continuation requires an agreed delivery offset, exact token history and compatible sampling state. Replaying the prompt alone risks repeating text.

Persist request start and final usage. Deliver usage through a durable outbox and [[Apache Kafka]]. Commit the charge identity and ledger entry together before acknowledging delivery. [[event-idempotency|Event idempotency]] handles replays. Reconcile missing final records separately and price cached input only once.

## What would justify more complexity?

- Test [[prefill-decode-disaggregation|separate pools]] if large prompts still stall readers after chunking. Measure the first-to-second-token gap as well as time to first token.
- Try speculative decoding when a cheap draft yields enough accepted tokens per verification pass to cover its cost. Discard rejected KV state and preserve the target sampling distribution. Evaluate quantized weights and KV independently for quality and memory savings.
- In the Heimdall lab, replay identical open-loop arrivals across six policies from round robin to deadline-aware placement. Hold seeds, model and GPU budget fixed. Compare cold and warm caches, inject stale reports and worker failure, and keep laptop measurements separate from fleet simulations. Start with the [[token-aware-routing|500 ms routing tie]].
