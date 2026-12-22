---
title: "DistServe"
type: entitie
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# DistServe

The [OSDI 2024 paper](https://www.usenix.org/conference/osdi24/presentation/zhong-yinmin) motivates a design question. Can independent scheduling of prompt processing and generation serve more requests within both latency targets?

Colocated workers share memory locally but a long prompt can interrupt ongoing generation. Separate pools allow different hardware allocations and [[inference-parallelism|parallelism]] choices. They introduce a state transfer on the request path.

For an interview comparison, replay identical arrivals at equal cost. Measure [[inference-goodput|goodput]], first-token delay and the first gap after handoff. The [[prefill-decode-disaggregation|53.7 ms transfer example]] is the practice document’s calculation, independent of the paper’s experiments.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
