---
title: "Prefill-Decode Disaggregation"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Prefill-Decode Disaggregation

Start with [[prefill-and-decode|both phases]] on one worker. If [[continuous-batching|chunking]] still leaves long prompts blocking readers, compare separate pools at equal cost and arrivals, as motivated by [[distserve|DistServe]].

## Price the transfer

At 320 KiB per position, an 8,192-token [[kv-cache|KV cache]] contains 2,684,354,560 bytes. One 400 Gbit/s link carries at most 50 billion bytes/s. Dividing gives **53.7 ms** with no contention, compression, reuse or overlap. At one million input tokens/s the fleet would move 327.68 GB/s.

If prefill emits the first token, the transfer may stall the second token beyond a 50 ms target. If decode emits it, the delay appears in time to first token. Measure both.

## Transfer ownership safely

Reserve destination memory first. Pin the revision and attempt, transfer compatible shards plus position, tokens and sampling state, and validate completeness. Release source references after acknowledgement or explicit abort. Expire abandoned reservations.

Choose the split only if [[inference-goodput|goodput per GPU-dollar]] improves after accounting for network contention, extra warm capacity and failed handoffs.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
