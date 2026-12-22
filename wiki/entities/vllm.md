---
title: "vLLM"
type: entitie
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# vLLM

In the practice design, each replica runs one model revision across one or more GPUs. The router chooses a replica once. **vLLM decides what runs on its next iteration.** Keeping those decisions local lets the engine validate available blocks against current allocations.

## Inside a replica

[[continuous-batching|Continuous batching]] replaces finished sequences while other streams continue. Decode-prioritized chunking spends spare token budget on prompts. [[paged-attention|PagedAttention]] lets each sequence grow incrementally, and [[prefix-caching|prefix caching]] can reuse complete blocks across compatible requests.

## When latency rises

Compare queue time, prompt work, token gaps, KV occupancy and preemptions. Rising preemption alongside recomputed tokens suggests that restoring evicted work consumes capacity needed to clear the queue. Reduce admissions and reclaim idle prefixes before increasing concurrency.

The source names SGLang and TensorRT-LLM as alternatives. Compare them on identical arrivals and [[inference-goodput|goodput]] targets. Check the installed engine’s metrics endpoint before using version-specific names.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
