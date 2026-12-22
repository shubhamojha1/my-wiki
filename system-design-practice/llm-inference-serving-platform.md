---
title: "LLM Inference Serving Platform"
type: source
tags: [system-design-practice, llm-inference, gpu, distributed-systems, kubernetes, scheduling]
created: 2026-12-22
---

# LLM Inference Serving Platform

**Design prompt.** Build a multi-tenant service that streams responses from large language models, handles unpredictable generation lengths and remains responsive when GPUs are scarce.

**Design decision.** Start with a token-aware router and colocated prefill and decode on continuously batched vLLM replicas. Optimize completed requests meeting latency objectives per GPU-dollar. Separate prefill from decode only after measuring both interference and the cost of moving state.

**Study route.** In a 60-minute interview, spend 5 minutes on scope, 10 on sizing, 10 on the request path, 20 on scheduling and memory, 10 on failures and scaling, and 5 on trade-offs. For a 90-minute session, add the disaggregation calculation and benchmark exercise.

**Related wiki pages** — [[Transformer]], [[Self-Attention]], [[Memory Bandwidth]], [[Latency vs Throughput]], [[Load Balancing]], [[Distributed Rate Limiter]], [[FlashAttention]].

## Contents

- [01. Problem and API contract](#01-problem-and-api-contract)
- [02. Requirements and assumptions](#02-requirements-and-assumptions)
- [03. Prefill and decode](#03-prefill-and-decode)
- [04. Latency and goodput](#04-latency-and-goodput)
- [05. Capacity estimation](#05-capacity-estimation)
- [06. Platform architecture](#06-platform-architecture)
- [07. Request lifecycle and streaming](#07-request-lifecycle-and-streaming)
- [08. Three levels of scheduling](#08-three-levels-of-scheduling)
- [09. KV allocation and PagedAttention](#09-kv-allocation-and-pagedattention)
- [10. Prefix caching](#10-prefix-caching)
- [11. Token-aware load balancing](#11-token-aware-load-balancing)
- [12. Admission control and fairness](#12-admission-control-and-fairness)
- [13. Multi-GPU execution](#13-multi-gpu-execution)
- [14. Prefill and decode disaggregation](#14-prefill-and-decode-disaggregation)
- [15. Model loading and cold starts](#15-model-loading-and-cold-starts)
- [16. Kubernetes control plane](#16-kubernetes-control-plane)
- [17. Autoscaling and burst control](#17-autoscaling-and-burst-control)
- [18. Failures and stream recovery](#18-failures-and-stream-recovery)
- [19. Storage, billing and consistency](#19-storage,-billing-and-consistency)
- [20. Observability and incident diagnosis](#20-observability-and-incident-diagnosis)
- [21. Performance optimizations](#21-performance-optimizations)
- [22. Cost and utilization](#22-cost-and-utilization)
- [23. Evolution plan](#23-evolution-plan)
- [24. Interview questions and answers](#24-interview-questions-and-answers)
- [25. Research and implementation references](#25-research-and-implementation-references)
- [26. Practical lab with Heimdall](#26-practical-lab-with-heimdall)
- [27. Sixty-second interview answer](#27-sixty-second-interview-answer)

## 01. Problem and API contract

A developer submits one HTTP request. The platform must choose a model revision, find enough GPU memory, share execution with unrelated users and deliver incremental text. A request can occupy a GPU sequence slot long after the first byte reaches the client.

```http
POST /v1/chat/completions HTTP/1.1
Host: inference.example.com
Authorization: Bearer <api-key>
Content-Type: application/json
Idempotency-Key: demo-42

{
  "model": "llama-3.1-70b-instruct",
  "messages": [
    {"role": "user", "content": "Explain how Kubernetes scheduling works"}
  ],
  "temperature": 0.7,
  "max_tokens": 512,
  "stream": true
}
```

The optional idempotency key is a platform extension. Bind it to the tenant and a fingerprint of the request. Reusing the key with different input should return a conflict. A repeated in-flight request should never launch a second billable generation by accident.

Return a request ID immediately. A streaming success carries a sequence of server-sent events (SSE). A simplified extract follows.

```text
data: {"id":"req_42","choices":[{"index":0,"delta":{"content":"Kubernetes"}}]}

data: {"id":"req_42","choices":[{"index":0,"delta":{"content":" selects"}}]}

data: {"id":"req_42","choices":[{"index":0,"delta":{},"finish_reason":"stop"}]}

data: [DONE]

```

Each event can contain zero, one or several tokens. A non-streaming caller receives one final JSON response. The client supplies conversation history. The execution engine owns temporary state while a generation is active.

## 02. Requirements and assumptions

| Priority | Scope |
|---|---|
| P0 | Multiple pretrained models, concurrent streaming and non-streaming generation, cancellation |
| P0 | Authentication, tenant isolation, token quotas, metering and billing |
| P1 | Immutable model versions, canaries, rollback and asynchronous batch inference |
| P2 | LoRA adapters and speculative decoding |

Training, fine-tuning, vector retrieval, conversation persistence and transformer architecture design are outside this service. Clarify whether traffic is interactive, batch or agentic before choosing capacity.

| Interview assumption | Working value |
|---|---:|
| Peak offered traffic | 1,000 requests/s |
| Mean prompt / completion | 1,000 / 250 tokens |
| Total context limit, including output | 131,072 tokens |
| Standard interactive P95 time to first token | < 500 ms |
| Standard interactive P95 inter-token latency | < 50 ms |
| Availability objective | 99.95% |
| Catalog | 20 models |
| Placement | One region, multiple availability zones |

Long contexts and batch jobs get separate objectives. A 128K prompt leaves no output room under a 128K combined limit. Render the actual chat template and count special tokens before validating the request.

Define availability over eligible requests. Count service-side rejections and interrupted streams as failures. Track malformed requests, quota violations and voluntary cancellations separately. Separate model and traffic classes in dashboards so a popular fast model cannot hide a failing slow one.

The sizing below uses one representative dense 70B model. Its rates and costs are hypothetical unless a specific benchmark is named.

## 03. Prefill and decode

For “The capital of France is”, all prompt tokens are available together. The first forward pass produces the distribution from which the model can sample “Paris”. To compute the distribution after “Paris”, the model must first know that token.

```mermaid
flowchart TD
  A[Render messages and tokenize] --> B[Prefill prompt]
  B --> C[Store keys and values by layer]
  C --> D[Sample and emit first token]
  D --> E{Stop condition?}
  E -->|No| F[Process last token and extend KV]
  F --> G[Sample and emit next token]
  G --> E
  E -->|Yes| H[Release sequence references]
```

**Prefill** processes known positions in parallel within each layer. Causal masking preserves the dependency on earlier positions. Large matrix multiplications often make this phase compute-bound. Long contexts can make attention itself expensive.

**Decode** ordinarily advances each active sequence by one token per iteration. Each new query attends to earlier keys and values. Earlier queries have already produced their outputs, so future steps need the old keys and values only. The KV cache saves repeated computation at the cost of growing memory consumption and traffic.

| Property | Prefill | Decode |
|---|---|---|
| Tokens per sequence per pass | A prompt or chunk | Usually one |
| Typical limiting resource | Compute | Memory bandwidth at small batches |
| KV access | Populate, possibly read earlier chunks | Read history and append |
| User-visible symptom | Delay before the first word | Pauses while reading |
| Main tuning knobs | Chunk size, prompt scheduling | Batch size, context load |

### A bandwidth ceiling

A dense 70B model in BF16 needs approximately $70\times10^9\times2=140$ GB of weights. An [H100 SXM](https://www.nvidia.com/en-eu/data-center/h100/) has 80 GB of memory and 3.35 TB/s peak bandwidth. With four equally sharded GPUs, each reads roughly 35 GB per ordinary decode step under a one-weight-read model.

$$
t_{\mathrm{weights}}=\frac{35}{3350}\ \mathrm{s}\approx 10.45\ \mathrm{ms}
$$

That gives about 95.7 steps/s. A batched matrix multiplication reuses the same weights across sequences. If the weight read dominated at every batch size, the aggregate ceiling would scale as follows.

| Batch | Idealized aggregate output tokens/s |
|---:|---:|
| 1 | 96 |
| 8 | 766 |
| 16 | 1,531 |
| 32 | 3,063 |

A batch of 32 does not give one user 3,063 tokens/s. It advances up to 32 users together. KV reads, kernel overhead, arithmetic and collectives eventually dominate. See [All About Transformer Inference](https://jax-ml.github.io/scaling-book/inference/) and [[Memory Hierarchy (GPU)]].

## 04. Latency and goodput

Measure at the client and inside the engine. A proxy that buffers output can make a healthy engine look slow.

- **TTFT** measures submission to first nonempty generated content. Include transport, gateway work, tokenization, admission, queueing, prefill, sampling and return transit. Some stages overlap.
- **ITL** measures successive token gaps. At the API, label measurements as event gaps if chunks combine tokens. An even 40 ms per token means 25 tokens/s per stream.
- **TPOT** averages time per subsequent output token. It is undefined for a response with fewer than two output tokens.
- **End-to-end latency** runs until the last output token for the formula below. Track trailing protocol completion separately.

$$
\mathrm{TPOT}=\frac{T_{\mathrm{last}}-\mathrm{TTFT}}{N_{\mathrm{out}}-1}
$$

For 250 tokens, 500 ms TTFT and 40 ms TPOT, elapsed time is $0.5+249(0.04)=10.46$ seconds. An average can hide a one-second pause. Record tail gaps and the longest stall per stream.

**Goodput** counts successfully completed requests satisfying a specified per-request rule per second. For example, require first content within 500 ms and the request’s P95 token gap within 50 ms. Evaluate short responses without a gap separately. Also publish fleet-level percentiles. A fleet percentile alone cannot classify an individual request.

| System | Completed/s | Fraction satisfying both | Goodput/s |
|---|---:|---:|---:|
| A | 1,000 | 65% | 650 |
| B | 900 | 95% | 855 |
| C | 800 | 99% | 792 |

B wins at equal cost and comparable offered traffic. Report offered, admitted, rejected, cancelled and interrupted traffic alongside goodput. Otherwise dropping difficult requests can make a service appear healthier. See [DistServe](https://www.usenix.org/conference/osdi24/presentation/zhong-yinmin) and [Revisiting SLO and Goodput Metrics](https://arxiv.org/abs/2410.14257).

## 05. Capacity estimation

### Arrival rates and concurrent work

At 1,000 requests/s, the service receives **1,000,000 prompt tokens/s** and generates **250,000 output tokens/s** on average at sustained peak. Track the two rates independently. Cache hits can shrink actual prefill work.

Little’s law gives $L=\lambda E[W]$. Assuming a stable admitted rate of 1,000/s and a **mean** duration of 10.46 s, there are about **10,460 in-flight requests**. This illustration assumes the mean separately. A percentile target cannot be substituted for a measured mean. Queued requests need no GPU KV allocation yet.

### KV memory per token

For full-context grouped-query attention, each layer stores both a key and a value per KV head. Let $L$ denote layers, $H_{KV}$ KV heads, $D$ dimensions per head and $B$ bytes per element.

$$
M_{\mathrm{token}}=2LH_{KV}DB
$$

The [Llama 3.1 70B configuration](https://huggingface.co/NousResearch/Meta-Llama-3.1-70B-Instruct/blob/main/config.json) uses 80 layers, 64 query heads, 8 KV heads and hidden width 8,192. Head dimension is $8192/64=128$. For BF16 KV, $B=2$.

$$
2\times80\times8\times128\times2=327{,}680\ \mathrm{bytes}=320\ \mathrm{KiB}
$$

Using all 64 query heads would overestimate this cache eightfold. Quantized KV, sliding windows and other attention architectures need different accounting.

| Cached tokens | KV memory across the replica |
|---:|---:|
| 1,024 | 320 MiB |
| 2,048 | 640 MiB |
| 4,096 | 1.25 GiB |
| 8,192 | 2.5 GiB |
| 16,384 | 5 GiB |
| 32,768 | 10 GiB |
| 65,536 | 20 GiB |
| 131,072 | 40 GiB |

### Memory per replica

Use decimal GB for device and weight estimates, binary GiB for the KV table. Assume four 80 GB GPUs, 140 GB of weights and a provisional 40 GB across the group for activations, graph capture, runtime and safety margin. That leaves 140 GB for KV.

$$
\left\lfloor \frac{140\times10^9}{327680}\right\rfloor=427{,}246\ \mathrm{tokens}
$$

| Tokens per sequence | Memory-only sequence limit |
|---:|---:|
| 1,250 | 341 |
| 4,096 | 104 |
| 8,192 | 52 |
| 32,768 | 13 |
| 131,072 | 3 |

Assume ideal sharding, no prefix sharing and no block rounding. Verify the tightest rank’s usable block count after warm-up. Latency usually constrains concurrency before this ideal limit.

### A measured saturation curve

[NVIDIA NIM benchmark archive, Llama 3.1 70B, version 1.3.0](https://docs.nvidia.com/nim/benchmarking/llm/1.0.0/performance) reports the following rounded results for **four H100s, FP8 TP4, 5,000 input and 500 output tokens**. This historical workload differs from the BF16 design. The latency columns are reported values, with no P95 guarantee inferred here.

| Concurrency | TTFT ms | ITL ms | Tokens/s |
|---:|---:|---:|---:|
| 1 | 237 | 17 | 56 |
| 5 | 432 | 18 | 263 |
| 25 | 658 | 29 | 830 |
| 50 | 952 | 40 | 1,170 |
| 100 | 1,313 | 69 | 1,378 |
| 150 | 1,973 | 99 | 1,429 |
| 200 | 2,850 | 127 | 1,455 |
| 250 | 11,284 | 140 | 1,488 |

From 100 to 250 concurrent requests, throughput rises about 8% while TTFT grows 8.6× and ITL more than doubles. From 50 to 250, throughput rises about 27%. Always name the comparison points when explaining saturation.

### Fleet estimate

Assume a separate mixed-workload test validates 8 requests/s per TP4 group at the required latency, equivalent to 8,000 input and 2,000 output tokens/s at the assumed mix.

$$
N_{\mathrm{base}}=\lceil1000/8\rceil=125,\qquad
N_{\mathrm{provisioned}}=\lceil125(1.25)\rceil=157
$$

That gives **628 GPUs** with 25% extra capacity relative to demand. A target of 75% utilization instead requires $\lceil125/0.75\rceil=167$ groups. Neither calculation alone guarantees survival of an entire zone loss.

For three balanced zones, 63 groups per zone leave 126 after losing one. That is 189 groups or 756 GPUs before further margins. Size each model separately using its traffic share, minimum warm replicas, failover policy and measured goodput. Do not multiply peak platform traffic by the catalog size.

## 06. Platform architecture

The **data plane** handles requests, generation and streaming. The **control plane** manages artifacts, placement, revisions, readiness and scaling. Existing healthy workers should continue serving their pinned revision during a temporary controller outage.

```mermaid
flowchart TD
  C[Clients] --> G[Regional gateway]
  G --> A[Authentication and quotas]
  A --> R[Model router and admission]
  R --> I[Interactive replicas]
  R --> L[Long-context replicas]
  R --> B[Durable batch queue]
  B --> W[Batch workers]
  I --> U[Usage events]
  L --> U
  W --> U
  U --> K[Ledger and analytics]
  M[Model registry] --> O[Deployment controller]
  T[Telemetry and autoscaler] --> O
  O --> P[Kubernetes GPU placement]
  P -.-> I
  P -.-> L
  P -.-> W
```

Separate queues first. Dedicate hardware when isolation or workload volume justifies it. An idle batch pool can waste expensive GPUs, while sharing without limits lets offline jobs damage interactive latency.

| Responsibility | Initial technology and rationale |
|---|---|
| Edge | Envoy with Istio for identity, traffic policy and streaming |
| Request placement | Go or Rust router with local load snapshots |
| Execution | vLLM for continuous batching and paged KV, compare SGLang and TensorRT-LLM |
| Placement | Kubernetes and an inference controller |
| Artifacts | Immutable object storage with a local NVMe cache |
| Durable metadata | PostgreSQL for tenants, versions and billing constraints |
| Quotas | Redis counters with bounded local leases where appropriate |
| Usage | Kafka for durable event delivery, ClickHouse for analytics |
| Observability | OpenTelemetry, Prometheus, Grafana and NVIDIA DCGM |
| GPU communication | NCCL collectives over topology-appropriate links, InfiniBand or RoCE across nodes |

Keep token generation local to the engine. The router selects a replica once. Its model state makes moving a sequence on every step prohibitively expensive.

## 07. Request lifecycle and streaming

```mermaid
sequenceDiagram
  participant C as Client
  participant G as Gateway
  participant R as Router
  participant E as Engine
  participant U as Usage log
  C->>G: Submit messages and deadline
  G->>R: Tenant and validated request
  R->>R: Pin revision and count tokens
  R->>E: Reserve capacity and dispatch
  E-->>R: Accept attempt
  E->>E: Allocate blocks and prefill
  E-->>G: First generated content
  G-->>C: SSE event
  loop Until stop or cancellation
    E->>E: Decode scheduled sequences
    E-->>G: Output chunk
    G-->>C: SSE event
  end
  E->>E: Close attempt and release KV
  E->>U: Durable usage record
  G-->>C: Stream completion
```

1. Authenticate the tenant, apply cheap request limits, validate the schema and resolve the model alias to a revision.
2. Render that revision’s chat template. Count tokens with the matching tokenizer and enforce context and token budgets. Bound CPU tokenization work for oversized payloads.
3. Select a compatible pool and worker. Dispatch with a logical request ID, unique attempt ID, deadline and cancellation handle.
4. The engine checks local capacity, queues the request, reuses eligible KV blocks and schedules prefill. It samples the first token and begins decoding.
5. End on EOS, stop sequence, output cap, timeout or cancellation. Release block references and reconcile billing exactly once per logical charge.

**Transport.** SSE fits one request followed by a one-way stream. Internally, gRPC streaming can propagate deadlines and cancellation. The diagram treats the router as a placement service. The gateway can open a direct stream to the selected worker using a short-lived reservation, avoiding an extra forwarding hop.

**Backpressure.** Disable response buffering on streaming routes. Cap the outbound queue per client. If a client stays slow beyond its grace period, cancel the generation. A stalled reader must never block a shared decode iteration. After HTTP headers have been sent, report an interrupted stream through the stream protocol.

## 08. Three levels of scheduling

| Scheduler | Decision | Timescale |
|---|---|---|
| Cluster | Which GPU group hosts a model replica? | Seconds to minutes |
| Router | Which ready replica accepts this request? | Milliseconds |
| Engine | Which token positions execute next? | Every generation iteration |

### Static versus continuous batching

Four requests need 10, 20, 100 and 15 output tokens. A fixed four-slot batch that cannot refill until the longest finishes has 400 possible sequence-steps and 145 useful ones. Slot utilization is 36.25%. That ratio measures occupied slots, distinct from physical GPU utilization.

[Orca](https://www.usenix.org/conference/osdi22/presentation/yu) introduced iteration-level scheduling. Reconsider the batch after each iteration and replace completed sequences with eligible newcomers. Assume replacements are ready to decode.

| Steps | Active sequences |
|---|---|
| 1–10 | A, B, C, D |
| 11–15 | E, B, C, D |
| 16–20 | E, B, C, F |
| 21 onward | E, G, C, F until the next completion |

### Chunked prefill

A 32,000-token prompt arriving while 50 streams decode every 30 ms can stall all readers during a monolithic prefill. [Sarathi-Serve](https://arxiv.org/abs/2403.02310) explores interleaving chunks with ongoing decode work.

```mermaid
flowchart TD
  P[Long prompt enters queue] --> S[Start iteration]
  S --> D[Schedule eligible decode tokens]
  D --> F[Fill remaining budget with prompt chunks]
  F --> X[Execute mixed batch]
  X --> C{Prompt complete?}
  C -->|No| S
  C -->|Yes| G[Sample first token and join decode pool]
```

At 2,048 scheduled tokens per iteration, 100 one-token decodes leave up to 1,948 prompt tokens. Memory, sequence limits and context cost can lower that allowance. Smaller chunks reduce interruptions but increase scheduling overhead. Larger chunks can improve prompt throughput and worsen tail ITL.

[vLLM tuning guidance](https://docs.vllm.ai/en/stable/configuration/optimization/) describes decode-prioritized chunking. Below is conceptual pseudocode. The capacity checks reserve blocks atomically and each candidate is visited at most once per loop.

```python
while serving:
    absorb_arrivals_and_cancellations()
    budget = MAX_BATCHED_TOKENS
    batch = []
    for req in fair_decode_snapshot():
        if budget == 0:
            break
        if kv.try_reserve(req, 1):
            batch.append(decode(req))
            budget -= 1
        else:
            mark_for_memory_recovery(req)

    for req in fair_prefill_snapshot():
        if budget == 0:
            break
        n = min(req.remaining_prompt, MAX_PREFILL_CHUNK, budget)
        if n > 0 and kv.try_reserve(req, n):
            batch.append(prefill(req, n))
            budget -= n

    if not batch:
        recover_capacity_or_wait_for_event()
        continue
    results = engine.execute(batch)
    advance_positions_and_sample_when_ready(results)
    release_finished_blocks()
    enqueue_output_without_blocking(results)
```

Protect older prompts against starvation by limiting new decode admissions or reserving a small prefill share when queue age rises. Skip blocked candidates so a large prompt cannot indefinitely block smaller feasible ones.

## 09. KV allocation and PagedAttention

Suppose four requests reserve 4,096 positions each and actually use 300, 900, 1,200 and 600. Only 3,000 of 16,384 reserved slots hold useful data, or 18.3%. Contiguous variable-size regions can also strand free space between live allocations.

[PagedAttention](https://arxiv.org/abs/2309.06180) maps each sequence’s logical KV blocks to physical blocks using a block table. Attention kernels read scattered physical blocks in logical sequence order.

```mermaid
flowchart TD
  A[Sequence A] --> TA[Logical blocks 0, 1, 2]
  B[Sequence B] --> TB[Logical blocks 0, 1]
  TA --> P7[Physical block 7]
  TA --> P2[Physical block 2]
  TA --> P9[Physical block 9]
  TB --> P4[Physical block 4]
  TB --> P1[Physical block 1]
```

With 16-token blocks, a 33-token sequence needs 3 blocks. It occupies 33 of 48 slots. The last block has room for 15 more tokens before the allocator needs a fourth block. Completed sequences release references. Shared immutable blocks remain usable while another sequence references them. A shared writable tail requires copy-on-write or separate storage.

The original paper reported 2–4× throughput over its evaluated baselines at comparable latency. Treat that as a historical result tied to those configurations.

### Memory pressure policy

1. Pause new admissions and evict unreferenced cached prefixes.
2. Preserve enough headroom for growing active sequences.
3. Preempt selected requests when necessary. Prefer victims with manageable recovery cost and sufficient deadline slack.
4. Recompute KV from tokens on resume, or offload and restore it if the engine supports this and transfer is cheaper.
5. Reject work that can no longer meet its deadline.

vLLM V1 documents recomputation as its default preemption mode. Repeated preemption can cause a feedback loop. Rebuilding state consumes GPU cycles, queue age rises and more requests collide with memory limits. Watch recomputed tokens alongside preemption counts.

## 10. Prefix caching

An enterprise assistant prepends 10,000 stable instruction and documentation tokens to every question. Computing those same positions repeatedly wastes prefill capacity.

```mermaid
flowchart TD
  P[Common 10K-token prefix] --> K[Immutable shared KV blocks]
  K --> A[Unique suffix A]
  K --> B[Unique suffix B]
  K --> C[Unique suffix C]
  A --> X[Decode A]
  B --> Y[Decode B]
  C --> Z[Decode C]
```

Identify reusable complete blocks by exact token history and execution compatibility. A conceptual key follows.

```python
block_id = hash_block(
    parent_block_id,
    token_ids,
    model_revision,
    adapter_id,
    position_and_attention_config,
    tenant_cache_namespace,
)
```

The parent matters. Identical tokens after different preceding contexts can produce different KV values. Include any other input affecting hidden states, such as multimodal embeddings. Validate the cache layout and data type before transferring physical blocks.

Use server-controlled namespaces for isolated tenants. [vLLM prefix caching](https://docs.vllm.ai/en/latest/design/prefix_caching/) supports cache salting. Avoid exposing another tenant’s cache presence through timing or logs. Keep stable prompts first and volatile fields late when semantics permit.

Prefix hits save prefill computation. The subsequent decoder still attends to the prefix. Measure reused prompt tokens divided by eligible prompt tokens, eviction rate and TTFT by hit length. A large unused shared prefix competes with active sequences for GPU memory.

## 11. Token-aware load balancing

[[Load Balancing Algorithms]] gives the usual starting point. Connection counts are a poor proxy when requests vary by orders of magnitude.

| Replica | Active sequences | Allocated KV tokens | KV utilization |
|---|---:|---:|---:|
| A | 10 | 300,000 | 90% |
| B | 30 | 45,000 | 15% |
| C | 20 | 120,000 | 40% |

Least connections chooses A, which has little room for sequence growth. Workers publish snapshots and cache events. Routers maintain in-memory state instead of querying a central database for every request.

```json
{
  "replica_id": "llama70b-17",
  "model_revision": "v3",
  "running_sequences": 42,
  "waiting_sequences": 8,
  "queued_prefill_tokens": 12500,
  "kv_cache_utilization": 0.61,
  "estimated_decode_tps": 1800,
  "p95_itl_ms": 38,
  "healthy": true
}
```

### Worked routing decision

Estimate queue time plus uncached prefill time plus a penalty for the effect on current decoders. Express all terms in seconds. For a 10,000-token prompt, assume 10,000 uncached tokens/s and equal decoder impact.

$$
\hat T=T_{\mathrm{queue}}+\frac{N_{\mathrm{input}}-N_{\mathrm{cached}}}{R_{\mathrm{prefill}}}+\Delta T_{\mathrm{decode}}
$$

| Replica | Cached prefix | Queue delay | Estimated first-token work |
|---|---:|---:|---:|
| A | 9,000 | 200 ms | 300 ms |
| B | 0 | 20 ms | 1,020 ms |
| C | 5,000 | 100 ms | 600 ms |

A wins if it can admit the request. If A’s queue grows beyond 500 ms, C becomes faster under these assumptions. Use profiled latency curves for real contexts because a suffix attending to a long cached prefix still incurs attention work.

### Selection and distributed state

1. Filter by revision, adapter, readiness, deadline, available blocks and supported context.
2. Combine likely prefix hits with a random sample of low-load workers.
3. Estimate total delay and SLO impact. Prefer the lowest feasible score, randomizing near ties.
4. Update local outstanding work immediately. Acquire an expiring worker-side reservation with a unique attempt ID.
5. On rejection, release estimates and try a different feasible worker within a bounded retry budget.

Local estimates alone cannot coordinate multiple routers. The worker is authoritative. Partition prefix indexes by model, stream allocation and eviction deltas, expire stale snapshots and rebuild after missed events. A stale hint may waste time. Exact worker-side validation prevents using unrelated KV. See [NVIDIA Dynamo KV routing](https://docs.nvidia.com/dynamo/v-0-8-1/components/router).

## 12. Admission control and fairness

Tenant A submits one 100,000-token prompt. Tenant B submits 100 prompts of 100 tokens each. A sends one hundredth as many requests but ten times the prompt tokens. Enforce separate controls.

| Limit | Resource protected |
|---|---|
| Requests per minute | Gateway and tokenization |
| Prompt tokens per minute | Prefill compute |
| Generated tokens per minute | Decode service |
| Concurrent streams | Sequence slots and connection buffers |
| Context and output caps | Worst-case sequence growth |
| Active KV budget | GPU memory and isolation |

Count actual prompt tokens, estimate generation length from observed distributions, enforce a hard output cap and reconcile unused quota. A quota reservation is distinct from physical KV allocation. Reserve all allowed output against a strict financial cap when required, while allocating physical memory incrementally.

A simple virtual cost for tenant $i$ with service weight $w_i$ is

$$
C_i=\frac{\alpha N_{\mathrm{input}}+\beta N_{\mathrm{output}}}{w_i}.
$$

Accumulate cost as work executes. Within the same service class, favor eligible tenants with less normalized service. Bound idle credit so returning tenants cannot monopolize the fleet. Calibrate coefficients by model, cache hit and context length. Long-lived KV occupancy may need an additional time-based limit. See [Virtual Token Counter](https://www.usenix.org/system/files/osdi24-sheng.pdf).

During overload, protect current streams, defer background jobs, bound queue age and shed work that cannot finish on time. Return HTTP 429 for quota violations and 503 for service capacity exhaustion before streaming starts. Include retry guidance and use jittered, bounded retries. An unbounded queue prolongs a traffic spike after arrivals normalize.

## 13. Multi-GPU execution

A 140 GB BF16 model exceeds a single 80 GB GPU before any KV allocation. Choose how to distribute operations, layers, requests and experts.

| Strategy | Unit distributed | Communication or scheduling cost |
|---|---|---|
| Tensor parallelism (TP) | Shards of one layer’s tensors | Frequent collectives |
| Pipeline parallelism (PP) | Groups of layers | Stage transfers, bubbles and imbalance |
| Data parallelism (DP) | Independent requests | Routing and duplicated weights |
| Expert parallelism (EP) | Experts in a mixture-of-experts model | Token dispatch, all-to-all traffic and skew |

### Tensor parallelism

```mermaid
flowchart TD
  X[Layer input] --> A[GPU 0 shard]
  X --> B[GPU 1 shard]
  X --> C[GPU 2 shard]
  X --> D[GPU 3 shard]
  A --> R[Collective communication]
  B --> R
  C --> R
  D --> R
  R --> O[Next operation]
```

Split matrix operations across ranks. Depending on the layout, ranks exchange partial results via all-reduce, reduce-scatter or all-gather. High-bandwidth NVLink or NVSwitch placement reduces synchronization cost. One slow rank can delay every step. More GPUs per replica can reduce latency while reducing the number of independent replicas available for a fixed fleet.

### Pipeline parallelism

```mermaid
flowchart TD
  A[GPU 0 layers 1–20] --> B[GPU 1 layers 21–40]
  B --> C[GPU 2 layers 41–60]
  C --> D[GPU 3 layers 61–80]
  D --> E[Sample and return next input]
  E --> A
```

Activations cross stage boundaries. Overlap different microbatches to keep stages busy. A single sequence must traverse every stage before the next token is known. Balance stages by measured execution time because equal layer counts can still produce different costs.

### Data and expert parallelism

```mermaid
flowchart TD
  R[Request router] --> A[Replica A with four ranks]
  R --> B[Replica B with four ranks]
  R --> C[Replica C with four ranks]
  A --> D[Independent KV pool A]
  B --> E[Independent KV pool B]
  C --> F[Independent KV pool C]
```

Replicate the model for aggregate capacity. Each replica owns independent cache state. For MoE layers, a learned router chooses experts per token. Dispatch tokens to ranks holding selected experts, execute their feed-forward layers and combine outputs. An overloaded expert can become the bottleneck even when fleet utilization looks moderate.

Benchmark TP2, TP4 and TP8 on a fixed GPU budget. TP2 may fit weights with inadequate KV headroom. TP8 can spend too much time communicating. Compare quantized variants separately and evaluate quality. See [vLLM parallelism and scaling](https://docs.vllm.ai/en/latest/serving/parallelism_scaling/).

## 14. Prefill and decode disaggregation

Colocated workers reuse local KV immediately. Under a mixed workload, long prompts may disrupt token delivery and decode-heavy traffic may delay new prompts. Separate pools let each phase use different hardware, parallelism and scaling policies.

```mermaid
flowchart TD
  R[Router] --> S[Reserve decode capacity]
  S --> P[Prefill scheduler]
  P --> A[Prefill group A]
  P --> B[Prefill group B]
  A --> K[Transfer compatible KV shards]
  B --> K
  K --> D[Decode worker confirms ownership]
  D --> X[Continue generation]
  X --> O[Stream to client]
```

A safe handoff pins the revision, assigns an attempt ID, reserves destination memory and transfers KV plus position, token and sampling state. Validate completeness before advancing. Release source references after acknowledgement or an explicit abort. A lease prevents abandoned transfers from retaining memory forever.

If prefill emits the first token, transfer latency may appear as a long first-to-second-token gap. If decode emits the first token, handoff delay contributes to TTFT. Measure both.

### Network budget

At 320 KiB per token, an 8,192-token prompt produces 2.5 GiB of BF16 KV. A 400 Gbit/s link carries at most 50 decimal GB/s. Assume one effective link, no reuse, no compression and no overlap.

$$
T_{\mathrm{transfer}}=\frac{8192\times327680}{50\times10^9}\approx53.7\ \mathrm{ms}
$$

| Context | KV size | Ideal transfer time |
|---:|---:|---:|
| 1,024 | 320 MiB | 6.7 ms |
| 4,096 | 1.25 GiB | 26.8 ms |
| 8,192 | 2.5 GiB | 53.7 ms |
| 32,768 | 10 GiB | 214.7 ms |
| 131,072 | 40 GiB | 859.0 ms |

At 1,000 requests/s and 1,000 input tokens per request, aggregate KV traffic reaches **327.68 GB/s**. Fabric contention, sharding conversion and control messages add overhead. Layerwise overlap can hide some transfer time from the client while still consuming network capacity.

Consider GPUDirect RDMA, InfiniBand or configured RoCE, parallel NICs, affinity to nearby workers, destination prefix reuse, compatible shard layouts and validated KV quantization. Avoid CPU staging where possible.

**Decision rule.** Compare equal-cost colocated and disaggregated pools on the same arrivals. Split only when less interference or more efficient hardware use outweighs transfer, duplicated capacity, idle headroom and handoff failures. Read [DistServe](https://www.usenix.org/conference/osdi24/presentation/zhong-yinmin) and [Mooncake](https://arxiv.org/abs/2407.00079).

## 15. Model loading and cold starts

Twenty new replicas loading 140 GB each require 2.8 TB of data if every copy is cold. At an effective 5 GB/s per replica, transfer alone takes 28 seconds, requiring 100 GB/s of aggregate source capacity for simultaneous downloads.

```mermaid
flowchart TD
  O[Immutable object storage] --> R[Regional artifact cache]
  R --> N[Node-local NVMe shards]
  N --> H[Host memory]
  H --> G[GPU HBM]
  G --> W[Profile memory and warm kernels]
  W --> T[Representative inference test]
```

Also budget node provisioning, image pull, CUDA startup, deserialization, communicator initialization, memory profiling and graph capture. Measure cold and warm time to readiness separately.

```mermaid
stateDiagram-v2
  [*] --> Pending
  Pending --> Downloading
  Downloading --> Loading
  Loading --> Warming
  Warming --> Ready
  Ready --> Serving
  Serving --> Draining
  Draining --> Stopped
  Loading --> Failed
  Warming --> Failed
  Serving --> Failed
  Failed --> Pending
  Stopped --> [*]
```

Pre-stage popular immutable revisions. Verify artifact digests. Coalesce simultaneous downloads of the same shard on a node, limit fleet-wide pulls and prefer nodes with warm artifacts when topology allows. Maintain spare ready capacity for bursts shorter than startup time. A running container becomes eligible for requests only after real inference succeeds.

## 16. Kubernetes control plane

Represent each desired deployment with a custom resource. This illustrative schema describes a standard 32K pool. A separate long-context deployment supports the platform’s 128K maximum.

```yaml
apiVersion: inference.platform.io/v1
kind: ModelDeployment
metadata:
  name: llama-70b-interactive
spec:
  model:
    uri: s3://models/llama-70b/v3
    revision: v3
    precision: bf16
  engine:
    type: vllm
    tensorParallelSize: 4
    maxModelLength: 32768
  resources:
    gpuType: H100
    gpuCount: 4
  scaling:
    minReplicas: 4
    maxReplicas: 100
  objectives:
    ttftMs: 500
    interTokenLatencyMs: 50
```

These bounds illustrate a pool, not the entire 157-replica fleet. The controller reconciles desired and ready replicas, records status conditions and retries failed reconciliation idempotently.

- Place compatible accelerators and verify interconnect topology.
- Stage artifacts, initialize all ranks and advertise only complete ready groups.
- Start a canary revision with separate KV namespaces. Compare quality, errors, TTFT, ITL and memory per token against the incumbent on similar workloads.
- Shift new traffic gradually. Pin active requests to their original revision. On regression, stop new canary assignments and drain safely.
- Mark terminating endpoints unavailable before sending shutdown signals. Replace a failed TP group as a coordinated unit.

**Fragmentation exercise.** Four nodes with two free GPUs each have eight devices free, yet none can host an intra-node TP4 group. Track feasible groups by topology. Use bin packing, dedicated pools and controlled draining to preserve large placements. Multi-pod replicas may require gang scheduling so partial groups do not hold resources while waiting for missing ranks.

## 17. Autoscaling and burst control

| Metric | Healthy saturation | Overload |
|---|---:|---:|
| GPU utilization | 95% | 95% |
| Waiting requests | 0 | 2,000 |
| P95 TTFT | 250 ms | 8 s |
| KV utilization | 45% | 98% |
| Preemptions | None | Frequent |

Utilization cannot distinguish these cases. Track uncached prompt arrivals, expected output demand, queued tokens, oldest wait, current sequences, KV growth, preemptions, tail latency and warm replicas.

For independent pools, let $C_p$ and $C_d$ be measured token rates per replica at the target latency. Use effective uncached prompt demand and measured context distributions.

$$
N_p=\left\lceil\frac{\lambda E[L_{\mathrm{uncached}}]}{C_p}\right\rceil,\qquad
N_d=\left\lceil\frac{\lambda E[L_{\mathrm{out}}]}{C_d}\right\rceil
$$

Check KV memory and network constraints independently. For colocated workers, use mixed-workload benchmark curves. Isolated peak prefill and decode rates cannot both be assumed available simultaneously.

| Horizon | Action |
|---|---|
| Immediate | Bound admission, protect streams, defer batch work |
| Next warm-up interval | Scale from forecast arrivals, backlog clearance rate and ready capacity |
| Recurring peaks | Pre-stage artifacts and warm the expected model mix |
| Sustained decline | Apply cooldown and drain the least valuable replicas gradually |

For a backlog of 120,000 uncached tokens to clear in 30 seconds, add 4,000 prompt tokens/s to the current arrival rate. Account for groups already warming to avoid repeatedly requesting the same capacity. See [NVIDIA Dynamo Planner](https://docs.nvidia.com/dynamo/knowledge-base/modular-components/planner).

## 18. Failures and stream recovery

The service accepts self-contained requests, but each active generation owns KV blocks, generated token history, position, sampling state, stop conditions and an execution attempt.

| Failure | Response |
|---|---|
| Gateway dies | Let the client query request status or retry with its original key |
| Router dies | Another router handles new work, stale reservations expire |
| Worker dies before client-visible output | Fence the old attempt and retry within deadline and retry budget |
| Worker dies after visible output | Report an interrupted stream by default |
| GPU OOM | Reduce admission, reclaim memory and quarantine an unhealthy replica |
| TP rank fails | Withdraw the coordinated group and restart affected ranks |
| Quota backend outage | Honor bounded leased capacity, fail closed for exhausted hard budgets |
| Billing consumer down | Retain durable events and monitor backlog |
| Model regression | Route new requests to the last healthy revision |
| Client disconnects | Propagate cancellation and reclaim blocks |

### Failure after 150 of 500 tokens

**A. Interrupt.** Surface a clear partial-result status. This is the baseline for ordinary chat. A transparent retry from the original prompt can duplicate or contradict already visible text.

**B. Recompute.** Save the exact input and committed output token IDs, pinned revision, adapter, positions, stop state and sampling parameters. Prefill the combined history on a replacement worker. Resume from the agreed output offset. Exact continuation may require RNG state and deterministic execution. Without client acknowledgement, the last delivered offset can be ambiguous.

**C. Checkpoint.** Transfer KV snapshots or deltas to a second tier or replica. Recovery can be faster, but the same transfer math from section 14 applies even when nothing fails. Reserve this for workloads with explicit recovery requirements.

```mermaid
flowchart TD
  A[Client disconnect or timeout] --> B[Gateway closes request]
  B --> C[Propagate attempt cancellation]
  C --> D[Engine stops scheduling sequence]
  D --> E[Release block references safely]
  E --> F[Finalize metered usage]
```

Make cancellation idempotent because completion and disconnect can race. Use worker-side deadlines so lost cancellation messages do not leave generations running indefinitely.

## 19. Storage, billing and consistency

PostgreSQL stores model revisions, entitlements and charge identities. The example below assumes one final billable record per logical request. Retain retry diagnostics in a separate attempt table.

```sql
CREATE TABLE model_versions (
    id UUID PRIMARY KEY,
    model_name TEXT NOT NULL,
    revision TEXT NOT NULL,
    artifact_uri TEXT NOT NULL,
    precision TEXT NOT NULL,
    status TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    UNIQUE (model_name, revision)
);

CREATE TABLE usage_records (
    request_id UUID PRIMARY KEY,
    tenant_id UUID NOT NULL,
    model_version_id UUID NOT NULL REFERENCES model_versions(id),
    input_tokens BIGINT NOT NULL CHECK (input_tokens >= 0),
    cached_tokens BIGINT NOT NULL CHECK (cached_tokens BETWEEN 0 AND input_tokens),
    output_tokens BIGINT NOT NULL CHECK (output_tokens >= 0),
    status TEXT NOT NULL,
    completed_at TIMESTAMPTZ NOT NULL
);
```

```mermaid
flowchart TD
  W[Engine metering] --> O[Durable usage outbox]
  O --> K[Kafka]
  K --> B[Idempotent billing consumer]
  K --> A[Analytics consumer]
  B --> P[Ledger with unique charge identity]
  A --> C[ClickHouse]
  P --> I[Invoice generation]
```

Use at-least-once delivery. Commit the deduplication identity and ledger mutation in one transaction, then acknowledge the event. If the process crashes after commit, replay finds the existing charge. Flag conflicting usage payloads for reconciliation. Record the applicable price version and distinguish cached input from uncached input to avoid counting prompt tokens twice.

A unique key prevents duplicate charges but cannot recover a missing event. Persist request start and final usage durably. Use periodic checkpoints where lost final events carry material cost. Reconcile orphaned attempts under a documented interrupted-stream policy. Avoid a database write on every token. Partition or archive high-volume usage history while retaining a reliable deduplication mechanism.

| State | Required behavior |
|---|---|
| Billing ledger | Transactional, idempotent updates |
| Model selection | Stable revision throughout the request |
| Entitlements | Strong validation or tightly bounded leases |
| Worker load and cache hints | Eventual consistency with worker validation |
| Analytics | Eventual consistency |
| Health | Fast expiry and readiness checks |

## 20. Observability and incident diagnosis

Instrument the client, gateway, router and engine. Trace request arrival, quota check, tokenization, admission, dispatch, queue exit, first token, last token and cancellation. Propagate logical and attempt IDs in traces. Keep raw prompts, secrets and high-cardinality identifiers out of metric labels.

**Service metrics.** Count offered, admitted, completed, aborted and rejected requests. Measure TTFT, ITL, longest gap, end-to-end latency, goodput, token rates and cost per million output tokens by model, revision, service class and length bucket.

**Engine metrics.** Examples from the [vLLM metrics documentation](https://docs.vllm.ai/en/stable/design/metrics/) follow. Check the installed release’s metrics endpoint before writing queries. Some metrics measure output events rather than individual tokens.

```text
vllm:num_requests_running
vllm:num_requests_waiting
vllm:kv_cache_usage_perc
vllm:time_to_first_token_seconds
vllm:inter_token_latency_seconds
vllm:request_queue_time_seconds
vllm:request_prefill_time_seconds
vllm:num_preemptions_total
```

**Hardware metrics.** Inspect SM activity, Tensor Core activity, HBM capacity and bandwidth, PCIe and NVLink traffic, clocks, power, thermal throttling, ECC and Xid errors, collective latency, network retransmissions and CPU tokenization time.

| Symptom | First evidence to compare | Likely corrective action |
|---|---|---|
| TTFT high, ITL normal | Queue time, prompt length, cache hit tokens | Add prefill capacity or isolate long prompts |
| TTFT normal, ITL high | Batch size, context sum, KV traffic | Reduce active decode load and test smaller chunks |
| Both high | Oldest wait, arrival rate, ready groups | Bound admission and restore capacity |
| GPU idle, queue growing | Tokenizer CPU, scheduler progress, blocked ranks | Fix the host or synchronization bottleneck |
| High KV and preemptions | Active blocks versus reusable idle blocks | Lower concurrency and reclaim unused prefixes |
| One slow replica | Clocks, thermal limits, ECC, link bandwidth | Drain and compare hardware |
| Multi-GPU regression | Collective timings and rank placement | Restore topology or investigate a slow rank |
| Client pauses, engine healthy | Gateway flush timestamps, proxy configuration | Remove buffering or fix backpressure |
| Throughput falls after rollout | Matched canary and baseline traffic | Roll back and isolate revision changes |
| Cancellations rise | First-token delay and client deadlines | Align deadlines and reduce waiting |

**Practice incident.** P95 TTFT rises from 350 ms to 3 seconds. ITL stays at 32 ms, GPU utilization stays near 90% and request rate is flat. Check uncached input tokens/s before adding hardware. A new template placing a timestamp first can destroy prefix reuse across an otherwise identical prompt. Compare reuse by revision, move volatile data after stable text if semantics allow, then replay and verify TTFT recovery.

## 21. Performance optimizations

### Precision

| Weight representation | Approximate raw storage for 70B |
|---|---:|
| FP32 | 280 GB |
| BF16 or FP16 | 140 GB |
| FP8 or INT8 | 70 GB |
| INT4 | 35 GB |

Include scales, metadata, non-quantized layers and workspace in a real budget. Weight precision and KV precision are independent. FP8 weights alone leave the BF16 KV calculation unchanged. Evaluate task quality, long-context accuracy and kernel support before switching.

### Speculative decoding

```mermaid
flowchart TD
  A[Current committed tokens] --> B[Draft proposes several tokens]
  B --> C[Target verifies candidates together]
  C --> D{All accepted?}
  D -->|Yes| E[Commit proposals and sample bonus token]
  D -->|No| F[Commit accepted prefix and correction]
  E --> G[Update KV and discard invalid suffix]
  F --> G
  G --> A
```

A cheap draft model proposes several tokens. The target evaluates them together. For stochastic decoding, use a correct acceptance and correction rule to preserve the intended distribution. Stop at EOS or the output cap. The verification step saves time only when accepted progress outweighs draft cost, verification overhead and additional memory. Measure accepted tokens per target pass, ITL and goodput at realistic concurrency. See [Leviathan et al.](https://arxiv.org/abs/2211.17192).

### Match the technique to the bottleneck

| Technique | What changes | Main caveat |
|---|---|---|
| [[FlashAttention]] | Tile exact attention to reduce movement between HBM and on-chip memory | Does not allocate sequence storage |
| PagedAttention | Map dynamic KV blocks through a table | Block and kernel layout matter |
| Continuous batching | Refill slots at iteration boundaries | New work competes with active streams |
| Chunked prefill | Limit prompt work per iteration | Smaller chunks add overhead |
| Prefix caching | Reuse exact prompt state | Reuse consumes memory and requires isolation |
| Speculative decoding | Advance several accepted positions per target pass | Low acceptance wastes work |
| Quantization | Reduce weight or KV bytes | Quality and hardware support vary |
| CUDA graphs | Replay captured execution shapes to reduce CPU launch overhead | Many shapes consume memory, padding wastes work |
| Tensor parallelism | Shard operations across ranks | Synchronization can dominate |
| Disaggregation | Scale prefill and decode independently | KV transfer and handoff complexity |

[FlashAttention](https://arxiv.org/abs/2205.14135) and PagedAttention address different layers of the stack. A kernel can perform tiled attention while reading a paged KV layout.

## 22. Cost and utilization

Assume a hypothetical price of USD 3 per GPU-hour, 628 GPUs provisioned continuously and a 30-day month.

$$
628\times3=1{,}884\ \mathrm{USD/hour}
$$

$$
1{,}884\times24\times30=1{,}356{,}480\ \mathrm{USD/month}
$$

A 10% reduction in billed GPU-hours saves USD 135,648 per month under these assumptions. Storage, CPU, networking, idle contractual commitments and operating costs are excluded. Saving GPU time only reduces spending if the capacity can be released or put to productive use.

$$
\mathrm{GPU\ cost\ per\ million\ output\ tokens}=
\frac{\mathrm{hourly\ GPU\ cost}\times10^6}{3600\times\mathrm{useful\ output\ tokens/s}}
$$

| Useful output rate on a USD 12/hour group | USD per million output tokens |
|---:|---:|
| 500 | 6.67 |
| 1,000 | 3.33 |
| 2,000 | 1.67 |
| 3,000 | 1.11 |
| 4,000 | 0.83 |

The numerator includes prefill time. Compare identical prompt mixes and quality targets. Count useful output separately from speculative drafts, discarded retries and abandoned sequences. Also track cost per successful request so longer answers cannot make efficiency appear to improve.

Prioritize reducing cancellation waste, improving batch occupancy and prefix reuse, choosing efficient precision and TP degree, and filling safe idle windows with interruptible batch jobs. Measure the incremental cost of each availability guarantee.

## 23. Evolution plan

| Stage | Introduce | Evidence needed |
|---|---|---|
| V1 | One node, streaming vLLM, TP and continuous batching | Correct generation, cancellation and baseline latency |
| V2 | Independent replicas and token-aware routing | One group cannot absorb offered load |
| V3 | Prefix reuse, fair queues and autoscaling | Repetition, demand spikes or tenant interference |
| V4 | Topology-aware placement and model controller | Stranded devices, slow rollouts or manual recovery |
| V5 | Separate prefill and decode | Measured phase interference exceeds transfer cost |
| V6 | Distributed KV reuse or speculative decoding | Cross-worker reuse or draft acceptance justifies overhead |
| V7 | Multiple regions and specialized pools | Geographic latency, resilience or cost requirements |

Keep a simpler fallback path for each optimization. If the cache index fails, serve uncached. If the draft model fails, use ordinary decoding. If a destination cannot accept KV, retry placement before emitting output or use a compatible colocated worker.

## 24. Interview questions and answers

Cover the answer column and explain each decision with a number or a failure mode.

| Question | Answer to defend |
|---|---|
| Why is decode often bandwidth-bound? | A small batch reads a large weight set for few output positions. TP4 needs roughly 10.45 ms just for ideal weight reads in the worked example. |
| Why does batching help? | More sequences reuse the same weights in a matrix operation. Aggregate throughput rises even when per-user speed barely changes. |
| Why stop increasing batch size? | KV capacity, bandwidth, compute and communication become limiting. Queueing and token gaps exceed the latency budget. |
| What does KV store? | Per-layer keys and values for prior positions, indexed by sequence and logical position. |
| Why omit old queries? | A new position uses its own query against previous keys and values. Old query outputs were already computed. |
| How do you size KV? | Multiply two tensors by layers, KV heads, head width, element bytes and cached positions. Use KV heads for grouped-query attention. |
| Why does one prompt stall other users? | A large prefill can occupy the accelerator before the next decode step. Split it into bounded chunks. |
| How does PagedAttention work? | A block table maps sequence positions to noncontiguous physical KV storage that grows on demand. |
| What is continuous batching? | Rebuild eligible work at iteration boundaries and refill completed slots immediately. |
| How do you handle unknown output size? | Enforce a maximum, estimate likely growth, reserve quota, grow KV incrementally and reconcile actual usage. |
| Why can round robin fail? | Equal request counts can represent vastly different prompt lengths, remaining generation and memory pressure. |
| Where should repeated prompts go? | Prefer the replica with the lowest feasible queue plus uncached work and decode impact. A cache hit alone need not win. |
| How do you prevent GPU OOM? | Maintain block headroom, limit admissions, reclaim unused prefixes, preempt selectively and profile runtime memory. |
| Why is a CPU-based HPA insufficient? | It misses queued tokens, KV exhaustion, model warm-up and latency. Feed workload-aware metrics to the scaler. |
| What if a TP rank dies? | Stop placing work on the group. Recover ranks together and fence previous attempts before retrying. |
| How do you resume a partial response? | Rebuild from exact committed tokens and compatible state with an agreed offset, or surface an explicit interruption. |
| Why separate prefill and decode? | Isolate latency and choose phase-specific hardware, parallelism and scaling. |
| What is the main disaggregation cost? | A single 8K BF16 cache takes about 54 ms on one ideal 400 Gbit/s link, excluding contention. |
| How do you prevent noisy neighbors? | Combine token quotas, weighted scheduling, concurrent KV budgets and separate latency classes. |
| How do you benchmark serving? | Replay fixed arrivals and length distributions through saturation. Include rejected and interrupted requests in the report. |
| How would you cut cost by 30%? | Attribute spending to idle time, redundant prefill, wasted generation and execution cost. Validate each change against equal quality and SLOs before claiming savings. |

## 25. Research and implementation references

### Foundations

1. [All About Transformer Inference](https://jax-ml.github.io/scaling-book/inference/) — derive arithmetic intensity, weight traffic and the transition between compute and bandwidth limits.
2. [Orca, OSDI 2022](https://www.usenix.org/conference/osdi22/presentation/yu) — explain iteration-level scheduling and selective batching.
3. [Efficient Memory Management for Large Language Model Serving with PagedAttention](https://arxiv.org/abs/2309.06180) — trace allocation, sharing and fragmentation.
4. [Sarathi-Serve](https://arxiv.org/abs/2403.02310) — reason about mixed decode and prefill batches.
5. [DistServe, OSDI 2024](https://www.usenix.org/conference/osdi24/presentation/zhong-yinmin) — evaluate latency-constrained goodput and phase separation.

### Distributed inference and kernels

- [Fairness in Serving Large Language Models](https://www.usenix.org/system/files/osdi24-sheng.pdf) — virtual token counters and service fairness.
- [Mooncake](https://arxiv.org/abs/2407.00079) — distributed KV storage, placement and scheduling.
- [SGLang](https://arxiv.org/abs/2312.07104) — RadixAttention, prefix reuse and structured programs.
- [Fast Inference from Transformers via Speculative Decoding](https://arxiv.org/abs/2211.17192) — exact sampling with draft proposals.
- [FlashAttention](https://arxiv.org/abs/2205.14135) — IO-aware attention computation.
- [Revisiting SLO and Goodput Metrics in LLM Serving](https://arxiv.org/abs/2410.14257) — how common metrics can mask stalls and dropped requests.

### Production systems and reproducibility

- [vLLM source](https://github.com/vllm-project/vllm), [optimization](https://docs.vllm.ai/en/stable/configuration/optimization/), [metrics](https://docs.vllm.ai/en/stable/design/metrics/) and [serving benchmarks](https://docs.vllm.ai/en/latest/cli/bench/serve/).
- [SGLang](https://github.com/sgl-project/sglang), [TensorRT-LLM](https://github.com/NVIDIA/TensorRT-LLM), [NVIDIA Dynamo](https://github.com/ai-dynamo/dynamo) and [llm-d](https://github.com/llm-d/llm-d).
- [Mooncake FAST ’25 trace release](https://github.com/kvcache-ai/Mooncake/tree/main/FAST25-release) — conversation, tool-agent and synthetic arrivals.
- [H100 specifications](https://www.nvidia.com/en-eu/data-center/h100/), [model configuration](https://huggingface.co/NousResearch/Meta-Llama-3.1-70B-Instruct/blob/main/config.json) and [NIM archived measurements](https://docs.nvidia.com/nim/benchmarking/llm/1.0.0/performance) — inputs to section 05.

Record exact engine commits, model artifacts and driver versions when reproducing results. Documentation branches named “stable” or “latest” can change.

## 26. Practical lab with Heimdall

**Research question.** When does prefix locality save enough prefill work to justify queueing behind a busy replica?

Extend a Go load balancer such as Heimdall with an OpenAI-compatible streaming route, per-tenant admission queues, worker telemetry and a reproducible trace runner. Keep the execution engine interchangeable.

```mermaid
flowchart TD
  T[Mooncake trace replay] --> G[Go inference gateway]
  C[Interactive test clients] --> G
  G --> Q[Per-tenant admission]
  Q --> R[Pluggable routing policy]
  R --> V[Local model worker]
  R --> S[Simulated replica fleet]
  V --> M[Worker telemetry]
  S --> M
  M --> R
  M --> P[Prometheus and Grafana]
```

### Comparison matrix

| Policy | What it sees | Failure to look for |
|---|---|---|
| Round robin | Request count | Long prompts concentrate on one worker |
| Least connections | Active streams | A few huge contexts beat many small ones |
| Least outstanding tokens | Estimated remaining work | Output prediction error |
| Power of two choices | Load on two random candidates | Both miss a useful warm prefix |
| Prefix-aware | Reusable blocks and queue time | Popular prefix creates a hotspot |
| Predicted SLO-aware | Profiled delay, KV pressure and deadlines | Stale telemetry or poor calibration |

### Experiment protocol

1. On an 8 GB RTX 4070 laptop, start with one small quantized model that fits alongside KV and runtime buffers. Measure service time by prompt length, context, batch occupancy and output length. Record the precise environment.
2. Simulate larger fleets using these distributions. Keep simulated results separate from physical measurements. A laptop run cannot establish H100 fleet performance.
3. Replay short chats, long documents, coding prompts, repeated system prompts, tool-agent traffic and mixed premium/free tenants. Include a cold-cache run and a repeat with warmed prefixes.
4. Use open-loop arrivals independent of completion times. A closed-loop client naturally slows down when latency rises and can conceal overload. Sweep through saturation, then inject a burst, stale load reports and a failed worker.
5. Keep workload, random seeds, arrival times, model revision and total GPU budget constant across policies. The router may estimate future lengths but must never read the trace’s true output length in advance.
6. Run repeated trials. Track offered, admitted and successful rates, P50/P95/P99 TTFT, ITL, longest stalls, cache reuse, preemptions, per-tenant fairness and cost per successful request.
7. Plot goodput versus offered traffic and P95 TTFT versus reusable prefix length. Publish one counterexample where the most sophisticated strategy loses. Explain the cause.

**First milestone.** Reproduce the three-replica example in section 11. Verify that A wins at 200 ms queueing, ties C at 500 ms and loses above it. Then expire A’s cache entry between selection and admission. Confirm correct generation, updated accounting and no duplicate attempt.

**Deliverable.** A runnable trace replay, six policy implementations, benchmark configuration, raw measurements and a concise report explaining which routing policy is worth deploying under each workload.

## 27. Sixty-second interview answer

> I’d start with a multi-tenant streaming gateway that pins a model revision, counts prompt tokens and enforces tenant budgets. A router chooses a ready GPU group using queued work, available KV blocks and reusable prefixes.
>
> Each group runs an inference engine with tensor parallelism inside a fast interconnect domain. I’d replicate groups to scale throughput. Within each replica, continuous batching fills free slots, paged KV allocation limits memory waste, and chunked prefill protects users already receiving tokens.
>
> A Kubernetes controller stages model weights, warms workers, manages rollouts and scales from token demand and latency. I’d propagate cancellations to the engine and meter each logical request idempotently.
>
> If long prompts still disrupt generation, I’d benchmark separate prefill and decode pools against the transfer cost. My decision metric is completed requests meeting both latency objectives per GPU-dollar, with rejection and interruption rates visible alongside it.

**Final recall exercise.** Without looking back, derive 320 KiB per cached token, explain the 53.7 ms handoff and show why the 628-GPU estimate alone does not guarantee zone failover. Those three calculations connect model internals, network design and service reliability.

