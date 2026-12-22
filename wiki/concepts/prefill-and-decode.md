---
title: "Prefill and Decode"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Prefill and Decode

[[prefill-and-decoding-explained|Full study guide]] — Follow “The sky is” through the KV cache, derive the arithmetic and memory costs, and see when the bottleneck changes.

For “The capital of France is”, all prompt positions are known. **Prefill** evaluates them together under causal [[self-attention|self-attention]], stores their keys and values and supplies the distribution for the first word, say “Paris”. **Decode** feeds “Paris” back in to predict what follows. The next input depends on the previous sample.

## Why batching helps

Large prompt matrices often keep compute units busy. Small decode batches often wait on [[memory-bandwidth|memory bandwidth]]. With 140 GB of BF16 weights evenly sharded over four [[H100]] GPUs, reading 35 GB per GPU at 3,350 GB/s takes about 10.45 ms. That idealized limit is roughly 96 steps/s before KV reads, communication and kernel overhead.

A batch of 32 reuses weights across 32 sequences. It could produce about 3,063 aggregate tokens/s under that model while each reader still gets at most one token per ordinary step. As contexts grow, [[kv-cache|KV traffic]] increases. Use [[continuous-batching|chunked prefill]] to control how long existing readers wait behind incoming prompts.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
