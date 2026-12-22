---
title: "PagedAttention"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# PagedAttention

Reserving 4,096 positions for each of four sequences using 300, 900, 1,200 and 600 positions fills just 18.3% of the reservation. Instead, give each sequence a block table. Logical blocks 0, 1 and 2 might point to physical blocks 7, 2 and 9. The kernel follows the table in logical order.

With 16 positions per block, 33 tokens use three blocks. Fifteen slots remain before another allocation. Release references when a sequence finishes. Shared immutable blocks survive while referenced. Copy a shared tail before writing to it.

## Two independent optimizations

[[flash-attention|FlashAttention]] tiles attention to reduce traffic between GPU memory levels. PagedAttention controls where [[kv-cache|KV state]] lives. A tiled kernel can read paged blocks.

Under pressure, first evict unreferenced [[prefix-caching|prefixes]] and preserve growth room. Repeatedly preempting active requests can force [[vllm|vLLM]] to rebuild expensive state, increasing queue time and causing more preemptions.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
