---
title: "KV Cache"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# KV Cache

Each layer of a causal [[transformer|Transformer]] saves prior keys and values. A new query attends to them during [[prefill-and-decode|decode]]. Old queries have already produced their outputs. Retaining K and V avoids rebuilding the history, though every new step still reads it.

## How much memory?

Multiply **2 × layers × KV heads × head width × bytes per element**. The factor two counts K and V. The example Llama 3.1 70B model has 64 query heads sharing eight KV heads. Using the query count would overestimate memory eightfold.

For BF16, 2 × 80 × 8 × 128 × 2 = 327,680 bytes = **320 KiB per position** across the replica. That is 2.5 GiB at 8,192 positions and 40 GiB at 131,072. Changing weight precision alone leaves these numbers unchanged.

## From bytes to admission

Subtract weights, activations, graph buffers and safety margin from device capacity. Check the most constrained shard. [[paged-attention|PagedAttention]] rounds allocations to blocks, [[prefix-caching|shared prefixes]] reduce duplicate storage, and active streams need room to grow. Moving the same bytes over a network constrains [[prefill-decode-disaggregation|phase separation]].

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
