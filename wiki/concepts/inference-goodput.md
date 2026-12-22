---
title: "Inference Goodput"
type: concept
tags: [llm-inference, gpu]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Inference Goodput

Measure time to first token (TTFT) from submission to first nonempty content. Inter-token latency (ITL) measures successive token gaps. A server-sent event may contain multiple tokens, so label client event gaps separately.

For 250 output tokens at 500 ms TTFT and 40 ms average time per subsequent token, elapsed time is 0.5 + 249 × 0.04 = **10.46 seconds**. The average can conceal a long stall. Record the worst gap too. A one-token answer has no subsequent gap.

## Which deployment wins?

Example rule per request: complete successfully, start within 500 ms and keep the request’s P95 gap within 50 ms. Evaluate short answers separately. At equal offered load and cost, 1,000 completions/s with 65% passing yields 650 qualifying requests/s. A slower fleet completing 900/s at 95% yields **855/s**.

Report offered, admitted, rejected, cancelled and interrupted traffic alongside goodput. Compare [[latency-throughput|latency and throughput]] across the same workload and cost. Use open-loop arrivals so slower responses cannot quietly reduce test demand.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
