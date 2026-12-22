---
title: "Prefix Caching"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Prefix Caching

A shared 10,000-token instruction block can be processed once and reused across questions. Reuse saves [[prefill-and-decode|prompt computation]]. Decode still attends to the full history, and retained blocks consume [[kv-cache|memory]].

## What counts as a match?

For each complete block, include its parent identity, exact token IDs, model revision, adapter, position and attention settings, and any other input affecting hidden states. Identical text after different histories can produce different values. Enforce a server-controlled tenant namespace. Validate the physical layout and precision when moving blocks.

## Diagnose a regression

First-token P95 jumps from 350 ms to 3 seconds while token gaps remain 32 ms. Compare reused tokens divided by eligible tokens and uncached tokens/s by revision. A timestamp inserted first changes every subsequent block’s ancestry. Move volatile text later if semantics permit and replay the same arrivals.

A popular prefix can become a [[cache-hot-key|hot key]]. Use [[token-aware-routing|queue delay]] to decide when a less complete hit is faster.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
