---
title: "Continuous Batching"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Continuous Batching

A fixed batch with output lengths 10, 20, 100 and 15 occupies four slots for 100 steps. Only 145 of 400 sequence-steps do useful work. That 36.25% measures slot occupancy. Physical GPU utilization is a separate measurement.

The Orca scheduling approach reconsiders eligible work after each iteration. At step 11 a newcomer can replace the ten-token request. At steps 16 and 21 two more slots open. This helps when replacements are waiting and fit in the [[kv-cache|KV cache]].

## Chunked prefill

Refilling slots creates a second problem. One 32K prompt can delay every reader. Following the Sarathi-Serve example, divide [[prefill-and-decode|prefill]] into bounded chunks. With 2,048 token positions available and 100 decodes due, at most 1,948 prompt positions fit. Reserve blocks before scheduling.

Smaller chunks shorten interruptions but add scheduling overhead. If prompts wait too long, reserve a prompt share or limit new decode admissions. Track both first-token and token-gap targets in [[inference-goodput|goodput]].

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
