---
title: "Inference Parallelism"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Inference Parallelism

A dense 70B BF16 model needs roughly 140 GB for weights alone. Two 80 GB devices leave little space for the [[kv-cache|KV cache]] and runtime. Choose a layout by measuring [[inference-goodput|goodput]] on a fixed fleet.

| Strategy | What is divided | Where time goes |
|---|---|---|
| Tensor | Matrix operations within a layer | Frequent collectives wait for the slowest rank. Prefer fast local links. |
| Pipeline | Consecutive groups of layers | Activations cross stages. Overlap microbatches to reduce idle gaps. |
| Data | Requests across independent replicas | Each copy consumes weight memory and has independent prefix state. |
| Expert | Experts in mixture-of-experts layers | Token dispatch and uneven expert demand can dominate. |

Compare two, four and eight GPUs per replica. Larger groups can reduce per-request delay while leaving fewer independent groups for [[token-aware-routing|routing]]. Four nodes with two free devices each still cannot host one four-device intra-node replica. Track complete groups and withdraw the group when a required rank fails.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
