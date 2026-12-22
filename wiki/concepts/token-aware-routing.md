---
title: "Token-Aware Routing"
type: concept
tags: [llm-inference, distributed-systems]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md"]
---

# Token-Aware Routing

[[load-balancing|Least connections]] can send a request to ten long streams using 90% of memory while thirty short streams use just 15% elsewhere. Filter by revision, adapter, readiness, context, deadline and available blocks first.

Estimate **queue delay + uncached tokens / prefill rate + delay imposed on active decoders**. Assume a 10,000-token prompt, 10,000 prompt tokens/s and equal decoder impact.

| Replica | Reusable tokens | Queue | Prompt work | Total |
|---|---:|---:|---:|---:|
| A | 9,000 | 200 ms | 100 ms | 300 ms |
| B | 0 | 20 ms | 1,000 ms | 1,020 ms |
| C | 5,000 | 100 ms | 500 ms | 600 ms |

A wins until its queue reaches **500 ms**. At that point A and C tie. Above it C wins. A real profile must also account for suffix attention over the cached history.

## When the router is wrong

Treat [[prefix-caching|cache locations]] as hints. Update local outstanding work on dispatch and obtain an expiring worker reservation keyed by attempt. The worker validates the match and [[inference-admission-control|capacity]]. If A’s prefix disappears, reprice uncached work or release and retry within budget. The Heimdall lab checks that this race launches only one active attempt.

See [[llm-serving-platform-design|LLM Serving Platform Design]] for the full worked example.
