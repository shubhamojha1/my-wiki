---
title: "Why is prefill often compute-bound and decoding often memory-bandwidth-bound?"
type: query
tags: [llm-inference, gpu, attention, system-design-practice]
created: 2026-12-22
sources: ["system-design-practice/llm-inference-serving-platform.md", "https://www.nvidia.com/en-us/data-center/h100/", "https://jax-ml.github.io/scaling-book/roofline/", "https://arxiv.org/abs/2305.13245", "https://huggingface.co/NousResearch/Meta-Llama-3.1-70B-Instruct/blob/main/config.json", "https://arxiv.org/abs/2205.14135", "https://arxiv.org/abs/2211.17192", "https://jax-ml.github.io/scaling-book/inference/"]
---

# Prefill and decoding, from the first word to the hardware limit

**The question to ask at every step is “How many positions can use these numbers while they are here?”** A model can read 1,024 supplied pieces of text together. When it writes the answer, it ordinarily has to choose piece 1 before it knows what to feed back to produce piece 2. That single dependency changes how efficiently the machine can work.

**How to take notes.** Copy the blockquotes on a first pass. On a second pass, cover each worked result and reproduce it. All times derived from hardware specifications are idealized bounds. No machines were benchmarked for these notes.

## 1. What goes in and what comes out

A **language model** is a function learned from text. Given text so far, it assigns probabilities to possible next pieces. **Inference** means running the learned function with its learned numbers fixed. Training changes those numbers. Here we only run the function.

A **token** is one entry in a fixed vocabulary of pieces. A **tokenizer** converts text into a list of integer identifiers. Spaces and punctuation can be part of a token. The following is a made-up vocabulary so we can check every step.

1. The user supplies a **prompt**, the starting text “The sky is”.
2. Its three tokens are “The”, “ sky”, “ is”, with IDs [12, 41, 9].
3. The model assigns “ blue” probability 0.7, “ grey” 0.2 and “ clear” 0.1 in a tiny example. The probabilities sum to 1.
4. **Greedy selection** takes the largest probability. **Sampling** draws according to the probabilities. Suppose we select “ blue”, ID 17.
5. To predict what follows, the model now needs the history [12, 41, 9, 17]. If we had selected “ grey”, the next distribution could differ.

This dependence on the model’s own earlier choices is called **autoregressive generation**. The **context** is the sequence the model can use at a given step. A context limit of 8,192 positions leaves at most 192 positions for output after an 8,000-token formatted prompt, including system instructions and special markers.

**Prefill** processes supplied tokens and gives the scores used to choose the first output. **Decoding** here means the repeated process of feeding a chosen token back to get the next distribution. Some software calls the selection itself decoding, or calls conversion from IDs to text decoding. We count model evaluations explicitly to avoid ambiguity.

> For a nonempty uncached prompt and 100 generated tokens, ordinary generation needs one full prompt evaluation and 99 further one-token evaluations. Splitting the prompt into chunks changes the number of executions. It leaves the dependency between outputs intact.

## 2. What the model does with a token

An ID is a lookup key. Token 41 is no more “twice as meaningful” as token 20 than seat 41 is twice as comfortable as seat 20. An **embedding** table turns an ID into a **vector**, an ordered list of numbers. For example, row 41 could be [2, 3]. A real model might have 8,192 numbers in that row. This length is the model’s **width**.

A **matrix** is a rectangular table. Three tokens of width two make a 3 × 2 matrix. A learned number is a **parameter**. Many parameters are **weights** arranged in matrices that transform each token’s vector. The changing intermediate results are **activations**. A **layer** is one stage that turns the current vectors into new ones.

### One transformation you can do on paper

The **dot product** multiplies corresponding entries and adds the products. For [2, 3] and [1, 4] the answer is 2 × 1 + 3 × 4 = 14. To multiply matrices, take each input row’s dot product with each weight column.

~~~text
Three input rows X       One weight matrix W      Output XW
[ 2  3 ]                 [ 1  2 ]                 [ 14  4 ]
[ 1  0 ]        times    [ 4  0 ]        gives    [  1  2 ]
[ 0  2 ]                                          [  8  0 ]
~~~

The first row’s second output is 2 × 2 + 3 × 0 = 4. The same four weights serve all three rows. We can evaluate the three rows simultaneously because row 2 of this multiplication never needs the result of row 1.

A **projection** is a learned transformation like this. With M rows of width D and N output columns, the output contains M × N numbers. Each needs D products. Using the standard convention of counting each multiply and accumulation as two floating-point operations, the cost is about **2MDN operations**. A floating-point number stores a numerical value with limited precision. One operation on such numbers is a **FLOP**. The convention counts an accumulation into zero too.

> One weight matrix has D × N entries whether there is 1 row or 1,024. The arithmetic grows with the row count. The number of distinct weights stays fixed.

## 3. How a position uses earlier text

A **Transformer** is a model built from repeated layers that mix information across positions and transform each position’s features. We use a decoder-only Transformer, meaning a single stack that predicts continuation from preceding text. There is no separate encoder processing another input.

### 3.1 Queries, keys and values

**Self-attention** gives each position a weighted mixture of information from allowed positions of the same sequence. Three learned projections of the current layer input make three vectors per position.

- A **query**, Q, represents what this position seeks.
- A **key**, K, represents how this position can match a query.
- A **value**, V, carries the information contributed when it matches.

One **attention head** is one such calculation. Take the query at position i, dot it with each permitted key at position j, and divide each score by the square root of the head width. The scaling limits how rapidly scores spread as more terms are summed. For width 4, a raw score of 6 becomes 3.

**Softmax** turns scores into positive weights totaling 1. Raise the constant e (about 2.718) to each score and divide by the sum. Scores [0, 0.693] give approximately [1, 2] before division, hence [1/3, 2/3]. If the values are [3, 0] and [0, 6], the result is [1, 4]. The model can thus change what it takes from the same history by changing the query.

### 3.2 Why the prompt can run in parallel without seeing the future

A **causal mask** permits position i to use positions 1 through i. Disallowed scores receive zero probability, commonly by treating their scores as negative infinity before softmax.

~~~text
                 Keys available to each query
                 The     sky     is      predicts after this row
Query The         ✓       ·       ·      The
Query sky         ✓       ✓       ·      The sky
Query is          ✓       ✓       ✓      The sky is
~~~

The last column names the history, not a predicted word. All three rows’ input vectors already exist at the start of the layer. We can form every Q, K and V together. The “is” query needs the “sky” **key and value from this layer’s input**. It need not wait for the “sky” attention output from this layer. That distinction resolves the apparent contradiction between causality and parallel execution.

Layer 2 still needs the outputs of layer 1. Eighty layers create 80 successive stages even with 1,024 known positions. Machines may also divide a large stage into smaller pieces.

### 3.3 One complete pass through a typical layer

1. **Normalize** the incoming row to control numerical scale. For example, dividing [3, 4] by its root mean square, √((9 + 16)/2) ≈ 3.54, gives approximately [0.85, 1.13]. Real implementations include a small stabilizing constant and learned scales.
2. Project to Q, K and V. Encode order. One method, **rotary position embedding** (RoPE), rotates pairs of Q and K coordinates by angles determined by position. Rotating [1, 0] by 90° yields [0, 1]. Relative rotations change dot products with distance.
3. Run causal attention across several heads. Join their outputs side by side. For example, 64 heads × 128 numbers give 8,192 features. Apply an output projection and add the original input back. This **residual connection** lets the layer add a change, so [2, 3] plus [0.1, −0.2] becomes [2.1, 2.8].
4. Normalize again. A **feed-forward network**, also called an MLP or multilayer perceptron, transforms each row independently. It can expand 8,192 features to 28,672, apply a nonlinear function and project back. A nonlinear function such as squaring cannot be replaced by one fixed matrix multiply. In a gated variant, a second projection controls how much of each expanded feature passes through. Add the result back.
5. Repeat with the next layer’s own weights. After the final layer and normalization, a vocabulary projection makes one score or **logit** per candidate token. Softmax gives probabilities. For ordinary prompt completion only the last prompt row needs vocabulary scores, though earlier rows supplied information throughout the stack.

> Inside a layer, attention mixes positions. The feed-forward network works separately on each position. Both use fixed learned matrices. Only attention needs access to earlier positions’ keys and values.

## 4. Trace a request down to the cache

A **cache** is stored work kept for reuse. In a causal model with fixed weights and unchanged positions, adding “ blue” cannot change the representation of “sky”. The mask forbids that dependency in layer 1, so the earlier rows are unchanged in layer 2, and the argument repeats to the top.

The **key-value cache**, or KV cache, saves each layer’s earlier K and V vectors. Each future query needs them. Old queries were used to make old outputs, and the new score uses the **new** query. Saving just the final layer’s K and V would leave the other 79 layers without their own history.

Assume each of “ blue”, “.” and the end-of-sequence marker (EOS) is one token. EOS tells the service to stop.

| Evaluation | Fresh input | Keys visible to the last query | Cached positions after evaluation | Selection |
|---|---|---|---:|---|
| Prefill | The sky is | The, sky, is | 3 | blue |
| Decode 1 | blue | The, sky, is, blue | 4 | . |
| Decode 2 | . | The, sky, is, blue, . | 5 | EOS |

**The off-by-one detail.** Immediately after choosing “ blue”, the service knows four IDs but has only three cached positions. “ blue” has not yet passed through the layers. During the next pass each layer forms its new Q, K and V, attends to prior entries plus the current one, and retains the new K and V. EOS need never be fed back if generation stops.

Without caching, these three evaluations would transform 3 + 4 + 5 = 12 input rows per layer. With caching they transform 3 + 1 + 1 = 5. The last query still considers five keys. Caching removes repeated construction of old representations while preserving the cost of consulting history.

> Model weights are shared by requests using the same model. KV entries usually belong to one exact history. A batch can reuse weights even when none of its prompts match.

## 5. The two costs of running a calculation

A **graphics processing unit** (GPU) has many arithmetic units. Specialized ones called **Tensor Cores** perform blocks of matrix arithmetic. Before an operation can use numbers, the machine must get them to those units.

Most weights of a large model sit in **high-bandwidth memory** (HBM), the GPU’s large local memory. Smaller, faster storage on the processor includes a shared hardware cache called L2, temporary storage shared by groups of workers, and registers holding operands close to arithmetic units. A **kernel** is a program running on the GPU. A matrix kernel works on small rectangles called **tiles** to reuse nearby numbers before fetching more.

A 140 GB model can stay on four GPUs across requests. “Reading the weights again” usually means moving pieces from GPU memory to arithmetic units again. It does **not** mean reloading 140 GB from disk every token. By the time the last layer finishes, most earlier layers’ weights have been displaced from small on-chip storage.

### 5.1 Capacity, bandwidth and latency

- **Capacity** measures how many bytes fit. Four 80 GB devices provide 320 GB in total if data can be divided appropriately.
- **Bandwidth** measures bytes moved per second. At 3.35 TB/s, moving 3.35 GB takes at least 1 millisecond (ms). One GB is a billion bytes and one TB is a trillion.
- **Latency** measures elapsed delay. A single read could wait hundreds of billionths of a second even on a high-bandwidth device. Many independent reads can overlap. Too few outstanding reads can leave bandwidth unused.
- **Compute throughput** measures arithmetic per second. One TFLOP/s means one trillion floating-point operations each second. At 1,000 TFLOP/s, one trillion operations take at least 1 ms.

**Precision** describes how numbers are represented. BF16, short for bfloat16, uses 16 bits or 2 bytes per number. One byte holds 8 bits. We use roughly **989 TFLOP/s dense BF16** and **3.35 TB/s** for one NVIDIA H100 SXM, a particular GPU variant. Dense here means ordinary matrix work without skipping a prescribed pattern of zero weights. [NVIDIA’s H100 table](https://www.nvidia.com/en-us/data-center/h100/) marks 1,979 BF16 TFLOP/s as including sparsity. The corresponding dense figure is about half. A peak for another precision or sparsity mode gives the wrong comparison.

### 5.2 Derive the roofline model

Suppose a kernel needs F operations and moves Q bytes across the HBM boundary. Here Q denotes a quantity of bytes, unrelated to the attention query. Let C be peak operations/s and W peak bytes/s.

~~~text
Arithmetic time floor  = F / C
Memory time floor      = Q / W
Elapsed time          >= max(F / C, Q / W)
~~~

If arithmetic needs 6 ms and transfers need 2 ms, perfect overlap lets the transfers finish within the 6 ms. With no overlap those two costs take 8 ms. The larger floor identifies the limiting resource in this idealized model. Dependencies and unused hardware can make actual time longer than either estimate.

**Compute-bound** means arithmetic is the main constraint. **Memory-bandwidth-bound** means moving bytes is the main constraint. For 6 ms of arithmetic and 2 ms of traffic, doubling bandwidth leaves the 6 ms floor unchanged. Doubling arithmetic speed reduces it to 3 ms. Swap the original times and the useful upgrade flips.

Divide operations by bytes to get **arithmetic intensity**, I. Rearranging F/C > Q/W gives F/Q > C/W. The point where the two times match is the **ridge point** of the roofline model, named for the shape of its performance ceiling.

~~~text
Achievable FLOP/s ≤ min(C, W × I)
H100 example ridge = 989 × 10^12 / (3.35 × 10^12)
                   ≈ 295 FLOPs per byte
~~~

At 10 FLOPs/byte the bandwidth ceiling is 33.5 TFLOP/s. At 500 FLOPs/byte the bandwidth would support 1,675 TFLOP/s but arithmetic peaks at 989. A measured kernel can fall below both ceilings. A tiny workload may spend most of its time starting kernels. A multi-GPU workload may wait on links.

> The hardware supplies a ratio of operations per byte. The workload demands a ratio of operations per byte. Compare them at the same memory boundary and precision. A phase name alone cannot identify a bottleneck.

For the derivation in hardware terms see [How To Scale Your Model, rooflines](https://jax-ml.github.io/scaling-book/roofline/).

## 6. Why the phases usually land on opposite sides

A **batch** is work executed together. Let B be the number of sequences participating, S the fresh prompt positions per sequence, and M the total fresh rows used in one matrix multiplication. Equal-length prefill gives M = B × S. Ordinary decode gives M = B. A 10,000-token history supplies 10,000 earlier positions to consult but just **one fresh row** for the next decode pass.

### 6.1 Count the bytes in one projection

Use the same M × D input and D × N weights from section 2. Assume BF16 inputs, weights and outputs, each read or written once at the HBM boundary. Ignore temporary storage. This is an optimistic traffic model for a standalone matrix multiplication.

~~~text
Operations                ≈ 2MDN
Read input                 = 2MD bytes
Read weights               = 2DN bytes
Write output               = 2MN bytes
Intensity                  ≈ MDN / (MD + DN + MN)
If D = N = 8,192           ≈ M × 8,192 / (8,192 + 2M)
If M is small versus width ≈ M FLOPs/byte
~~~

**Why M appears.** Each two-byte weight participates in one multiplication and accumulation per fresh row. One row gets two operations from those two bytes. A tile of 32 rows can get 64 operations out of the same weight. That is the origin of the 32-fold improvement in the weight-only estimate. Input and output traffic reduce the gain.

| Example for the same projection | Fresh rows M | Ideal FLOPs/byte | Limiting floor at 295 |
|---|---:|---:|---|
| One decode stream | 1 | 1.0 | Memory |
| 32 decode streams or one short prompt | 32 | 31.8 | Memory |
| One prompt chunk | 256 | 240.9 | Memory |
| 320 fresh rows | 320 | 296.8 | Close to equal |
| One longer prompt | 1,024 | 819.2 | Compute |

For one row, the weights occupy 134,217,728 bytes and the work is about 134 million operations. At peak rates that is about **40.1 microseconds of traffic versus 0.136 microseconds of math**. A microsecond is one millionth of a second. At 1,024 rows the work grows to 137.44 billion operations, but total minimum traffic only reaches 167.77 MB. Now it is **50.1 microseconds of traffic versus 139 microseconds of math**.

### 6.2 What changed physically?

One decode row times a matrix is a matrix-vector operation, often called **GEMV** (general matrix-vector multiplication). There are many columns to work on, but each weight has little reuse. A large prefill is a matrix-matrix operation called **GEMM** (general matrix-matrix multiplication). A kernel can reuse a weight tile over many input rows and keep the arithmetic units occupied.

A parallel GPU can execute many products even for one token. The problem is how many useful products it gets per byte fetched. And 1,024 prompt positions need not all fit in registers together. Tiling gives partial reuse. Repeated loads, uneven shapes and extra intermediate writes reduce actual intensity.

**Decision.** Count fresh rows per matrix on each device. The simplified weight-only crossover near 295 rows becomes roughly 318 when this square projection includes input and output. Neither is a universal batch recommendation. Smaller projections, different precision, split matrices and attention have different ratios.

> A long prefill spends one read of a weight on many known positions. A single decode stream spends roughly one read on one new position. The next position cannot join that same multiplication because its identity depends on the result. Batching independent streams gets some reuse back.

## 7. The second cost grows with context

The projection calculation leaves out attention between positions. Let T be the number of earlier cached positions and S the number of new positions in this pass. Assume **full attention**, meaning every new query can use the entire permitted history.

### 7.1 Count query–key pairs

New row 1 can see T + 1 positions, row 2 sees T + 2 and so on. Add those lengths.

~~~text
Pairs for a chunk = S × T + S(S + 1)/2
Fresh prefill     = S(S + 1)/2                 when T = 0
One decode pass   = T + 1                      when S = 1
~~~

A four-token prefill has 1 + 2 + 3 + 4 = 10 pairs. Eight tokens give 36. Going from 4,096 to 8,192 tokens raises pairs from 8,390,656 to 33,558,528. Doubling the prompt roughly quadruples attention work, while it doubles the linear projection work. This is why claiming the *entire* prefill always takes quadratic time is too broad.

With T = 8,192, the next query sees 8,193 positions. Twice the history means about twice the attention work **per decode step**. Across G one-token evaluations the total is GT + G(G + 1)/2. For T = 100 and G = 3 this is 101 + 102 + 103 = 306. If prefill already emitted the first of four requested tokens, G is three.

For one head of width d, a pair costs about 2d operations for the query-key dot product and 2d for applying the resulting weight to a value. Ignoring softmax and masking overhead, attention therefore costs about 4 × d × query heads × layers × pairs. With 80 layers and 64 heads of width 128, each extra pair across the model costs about 2.62 million operations. At 8,192 visible positions that is roughly 21.5 billion operations per fresh decode row, in addition to the learned projections.

### 7.2 Size the cache from the model architecture

**Architecture** means the model’s arrangement of layers, heads and connections. In **multi-head attention** (MHA), each query head has its own K and V head. **Grouped-query attention** (GQA) shares each K and V head among several query heads. **Multi-query attention** (MQA) shares one K and V head across all query heads. Each query still computes its own attention weights. [The GQA paper](https://arxiv.org/abs/2305.13245) describes the quality and speed trade-off.

Use the [Llama 3.1 70B configuration](https://huggingface.co/NousResearch/Meta-Llama-3.1-70B-Instruct/blob/main/config.json). The name 70B indicates about 70 billion parameters. With width 8,192 and 64 query heads, head width is 128. Eight KV heads means eight queries share each KV head.

~~~text
Bytes per cached position across the whole model
= 2 arrays × layers × KV heads × head width × bytes per number
= 2 × 80 × 8 × 128 × 2
= 327,680 bytes = 320 KiB
~~~

One KiB is 1,024 bytes. One GiB is 1,073,741,824 bytes. Keep these binary units separate from decimal GB.

| History length | One BF16 GQA sequence | 32 independent sequences |
|---:|---:|---:|
| 1,024 | 0.3125 GiB | 10 GiB |
| 8,192 | 2.5 GiB | 80 GiB |
| 32,768 | 10 GiB | 320 GiB |
| 131,072 | 40 GiB | 1,280 GiB |

For the same 64 queries at 8,192 positions, 64 KV heads would need 20 GiB, eight need 2.5 GiB, and one needs 0.3125 GiB. These are architecture comparisons. Silently discarding seven heads of an already trained model changes its computation.

### 7.3 Why caching can leave attention bandwidth-bound

At each old position, one BF16 key and value of width 128 cost 512 bytes per KV head. One query head does about 512 operations on those vectors. That gives about **1 FLOP/byte**. Eight query heads sharing that loaded tile can reach roughly **8 FLOPs/byte** if the implementation actually reuses it. Both are far below 295. More independent users add more independent histories. They do not multiply reuse of the same history the way they multiply reuse of weights.

During prefill, many new queries can reuse each tile of keys and values. A naive implementation writes a large table of attention scores to HBM and reads it again. One 8,192 × 8,192 table at two bytes per entry already takes 128 MiB per head if stored as a full square. **FlashAttention** processes tiles and updates a running maximum, normalization sum and weighted output so the full score table need not travel to HBM. It preserves the mathematical attention calculation, subject to rounding. The number of allowed pairs still grows quadratically. [FlashAttention paper](https://arxiv.org/abs/2205.14135)

> There are two big reads in ordinary decode. The weight read is roughly shared across the batch. The history read grows roughly with the sum of the active context lengths. A large batch can make the projections compute-bound while attention remains bandwidth-bound.

## 8. Decisions that change the result

### 8.1 Batch size and the user’s clock

**Time to first token** (TTFT) runs from submission to first visible generated content. It includes network travel, waiting, tokenization, prefill and selection. **Inter-token latency** (ITL) is the gap between successive generated tokens. If a server combines four tokens in one network message, the client sees a message gap. It cannot infer four individual generation times from one arrival.

**Throughput** counts work completed per second across users. At one token per stream every 40 ms, each user gets 25 tokens/s. With 32 active streams the service produces 800 tokens/s. If doubling to 64 streams raises the gap to 60 ms, throughput rises to about 1,067 tokens/s while each user falls to 16.7 tokens/s.

For a 250-token answer with 500 ms TTFT and mean gap 40 ms, total time to the last token is 0.5 + 249 × 0.04 = 10.46 seconds. An average can hide a one-second pause. A **percentile** describes a cutoff in sorted measurements. A 95th percentile (P95) of 50 ms means about 95% of observed gaps are at most 50 ms. Also inspect each stream’s longest pause.

| Choice | Prefill effect | Decode effect |
|---|---|---|
| Batch several short prompts | Eight 32-token prompts give 256 fresh rows. Waiting to fill the batch adds queue time. | A large prompt batch may delay the next output of existing streams. |
| Batch more independent decoders | With fixed capacity, fewer slots remain for prompts. | More weight reuse, more private KV reads and possibly longer gaps. |
| Pack variable lengths | Prompts of 10 and 1,000 tokens need 1,010 useful rows. Padding both to 1,000 processes 2,000 rows if padding is actually computed. | Finished streams can waste empty slots until the longest ends. |

Packing means storing useful rows together with boundaries that prevent one user attending to another. Even at equal row count, one 1,024-token prompt has 524,800 attention pairs and 32 separate 32-token prompts have only 16,896. Their projection work can look similar while their attention work differs by about 31 times.

**Continuous batching** rebuilds the eligible set after each generation iteration. Four streams needing 10, 20, 100 and 15 steps use 145 of 400 possible slots in a fixed batch. Refilling slots as streams end recovers potential work when arrivals are waiting. That 36.25% describes occupied slots, not measured GPU utilization.

**Chunked prefill** divides a prompt into smaller portions. With 2,048 fresh positions allowed per iteration and 100 ongoing decodes, up to 1,948 positions remain for prompts. A 4,000-token prompt could take chunks of 1,948, 1,948 and 104. Later chunks attend to earlier ones. Smaller chunks let active readers advance sooner but can lower weight reuse, repeat earlier KV reads and delay the new user. Reserving all slots for existing decoders can leave prompts waiting indefinitely. Track oldest wait as well as token gaps.

### 8.2 Context and cache policy

1. **Reuse an identical prefix.** If 9,000 of 10,000 prompt tokens match a stored beginning, only 1,000 fresh rows remain. Their attention still covers 9,000,000 old-to-new pairs plus 500,500 within the suffix. Match the entire preceding token history, model version, positions and tenant permissions. Changing the first token can invalidate every later cached block. A fully cached prompt may still need the final row recomputed if the next-token scores were never stored.
2. **Allocate in blocks.** PagedAttention maps logical positions to GPU memory blocks. A 33-token sequence in 16-token blocks occupies 48 slots. Fifteen are free to grow into. This reduces wasted reservations and enables sharing. It does not remove the work of reading all visible positions. FlashAttention and paged allocation can coexist.
3. **Limit visibility if the model supports it.** Sliding-window attention can restrict a query to the latest 4,096 positions. Compared with 32,768 visible positions that can reduce history reads eightfold for an affected layer. Direct access to older tokens is lost. Some models mix local and full layers. Compute each layer’s cache separately.
4. **Separate the phases across machines only after measuring interference.** Moving 2.5 GiB over one 400 gigabit/s link takes at least 2,684,354,560 / 50,000,000,000 = 53.7 ms without overlap or compression. If prefill sends the first token before transfer, the delay may hit the second token. Otherwise it may hit TTFT. Reserve destination memory before transfer.

### 8.3 Model design and numerical format

| Decision | Why it could help | What to check |
|---|---|---|
| Change depth or width | Doubling identical layers doubles serial stages and KV bytes. Doubling both dimensions of a square weight matrix quadruples its weights. | Wider matrices may use arithmetic units better. More weights increase decode traffic. KV depends on KV heads and head width. |
| Use fewer KV heads | Eight KV heads instead of 64 reduce stored K and V eightfold at fixed head width. | Query count and score computations remain. Verify quality and kernel reuse. |
| Quantize weights | Quantization represents values with fewer bits. Going from 16 to 8 bits reduces raw 70B weight storage from 140 to 70 GB. | Scale factors, conversion and unsupported kernels cost time. Faster arithmetic hardware can also raise the ridge point. Test model accuracy. |
| Quantize KV separately | Eight-bit KV reduces 2.5 GiB to about 1.25 GiB before metadata. | Check long-context accuracy and conversion overhead. Weight compression alone leaves KV intact. |
| Choose mixture of experts (MoE) | A learned router might choose two of eight feed-forward networks per token. That token uses only part of the available weights. | A batch can touch all eight experts. Uneven assignments shrink useful rows per expert and may require cross-device transfers. |

**Speculative decoding** changes how many candidate positions can be evaluated together. A cheaper draft model might propose four tokens. The target model can evaluate the proposed continuation in parallel because those guesses are supplied inputs. If only two are accepted, discard invalid later state and correct the next token. With random sampling, a proper acceptance and correction procedure is required to preserve the intended distribution. Count accepted progress per second including draft cost. Low acceptance or an already busy GPU can erase the benefit. [Speculative decoding paper](https://arxiv.org/abs/2211.17192)

### 8.4 Hardware and placement

**Which upgrade helps?** Consider three hypothetical devices running exactly the same precision and work. Numbers below are floors for 100 billion operations and 10 GB of traffic, an intensity of 10 FLOPs/byte.

| Device | Peak arithmetic | Bandwidth | Math floor | Traffic floor |
|---|---:|---:|---:|---:|
| A | 100 TFLOP/s | 1 TB/s | 1 ms | 10 ms |
| B | 200 TFLOP/s | 1 TB/s | 0.5 ms | 10 ms |
| C | 100 TFLOP/s | 2 TB/s | 1 ms | 5 ms |

For 2 trillion operations on those same 10 GB, A needs at least 20 ms, B needs 10 ms and C needs 20 ms. The ranking changes with reuse. Doubling capacity alone can let a larger batch fit without changing either transfer time for the original work.

**Where should four GPUs go?**

- **Tensor parallelism** divides operations inside a layer. Four equal parts of 140 GB leave 35 GB per device. Devices must combine partial answers. An all-reduce, for example, sums partial values and distributes the result to every participant. Frequent exchanges favor fast local links such as NVIDIA NVLink. A slow participant delays the group.
- **Pipeline parallelism** assigns successive stages, for example 20 of 80 layers per device. Four different groups of requests can occupy four stages once the pipeline fills. One sequence still traverses all four before its next token is known.
- **Data parallelism** puts copies on separate devices or groups. Two complete four-GPU groups can serve two independent batches. Replicas improve aggregate capacity and duplicate weights. Each has its own history cache.

Moving weights from host memory can override the HBM estimate. Fetching even 10 GB per step over a hypothetical 50 GB/s host link takes 200 ms before overlap. For a very small model that stays in fast on-chip cache, the opposite can happen. HBM traffic falls and kernel startup or arithmetic may dominate.

For a broader treatment of parallelism and serving, see [All About Transformer Inference](https://jax-ml.github.io/scaling-book/inference/).

## 9. Worked case from prompt to steady generation

Assume four H100 SXM devices, a dense 70-billion-parameter BF16 model, evenly divided work and cache, full attention and no prefix reuse. Use 140 GB of weights, 3,956 TFLOP/s of combined arithmetic and 13.4 TB/s of combined HBM bandwidth. This assumes all four devices work simultaneously with perfect balance. It omits synchronization, sampling, intermediate traffic and many smaller operations.

### Step 1. Check what fits

Four 80 GB devices give 320 GB. Subtract 140 GB of weights and an assumed 40 GB for temporary results and runtime reservations. That leaves 140 billion bytes for KV, or floor(140,000,000,000 / 327,680) = **427,246 positions**. At 8,192 positions each, 52 sequences just fit arithmetically. That leaves only 1,262 positions to share for growth. If each needs room for another 512 positions, floor(427,246 / 8,704) = **49** before block rounding. Measure actual free space on the most constrained device.

### Step 2. Prefill one 1,024-token prompt

Approximate the major dense transformations as one multiply and accumulation per active weight per row. This gives roughly 2 × 70 billion = 140 billion operations per row. It is a sizing shortcut because embedding lookups, final vocabulary scores and attention have different costs.

~~~text
Projection arithmetic ≈ 1,024 × 140 billion = 143.36 trillion operations
Arithmetic floor      ≈ 143.36 / 3,956 seconds = 36.24 ms
Weight read floor     ≈ 140 / 13,400 seconds  = 10.45 ms
Attention pairs       = 1,024 × 1,025 / 2    = 524,800
KV written            = 1,024 × 320 KiB      = 320 MiB
~~~

The arithmetic estimate exceeds one weight read by about 3.5 times. The projections are plausible compute-bound work. At only 32 fresh positions the same arithmetic estimate is 1.13 ms against 10.45 ms of weight reads. Even **prefill** can be bandwidth-bound. Neither calculation predicts client TTFT on its own.

### Step 3. Decode the next token

The 1,024-token prefill supplies output 1. Feeding that token back uses one fresh row. The dense arithmetic floor falls to 140 billion / 3,956 trillion ≈ **0.0354 ms**. The weights still cost about **10.45 ms** to read. Consulting 320 MiB of old KV adds about 0.025 ms of ideal HBM traffic. Both reads use the same bandwidth, so add bytes before dividing by bandwidth.

### Step 4. Repeat with 8,192 cached positions per user

Assume one full weight read per iteration and one read of every old KV entry. The table ignores new writes and uses independent histories. The last two columns are optimistic ceilings from traffic alone.

| Active users | KV read per iteration | Weight + KV time | Tokens/s per user | Total tokens/s |
|---:|---:|---:|---:|---:|
| 1 | 2.68 GB | 10.65 ms | 93.9 | 94 |
| 8 | 21.47 GB | 12.05 ms | 83.0 | 664 |
| 32 | 85.90 GB | 16.86 ms | 59.3 | 1,898 |

For 32 users, (140 + 85.90) GB / 13,400 GB/s ≈ 0.01686 s. Divide 1 by that time for one user and 32 by it for the whole batch. Weight bytes per output fall from 140 GB to 4.375 GB. History bytes per output remain 2.68 GB.

**Where would the two reads be equal?** Divide 140 GB by 2.684 GB per sequence. The result is about 52.2 sequences. That nearly matches the capacity limit because this example happens to reserve as many bytes for KV as for weights. It is unrelated to the projection crossover near 318 rows. In this configuration memory fills before that many independent long streams can run.

### Step 5. Test the diagnosis

1. Fix model version, precision, hardware, prompt lengths, output lengths and cache state. Warm the system with several runs so startup is measured separately.
2. Hold batch at 1. Compare 32, 256 and 1,024 fresh prompt rows. Record prompt execution time separately from waiting. Plot fresh rows per second.
3. Hold history at 8,192. Compare 1, 8 and 32 decoders. Measure both aggregate tokens/s and per-stream gaps. Repeat at 1,024 history to expose the KV contribution.
4. Use a profiler, a tool that measures kernel execution, to inspect HBM bytes/s, matrix arithmetic, launch gaps and communication. High HBM traffic near sustainable bandwidth plus low arithmetic use supports a bandwidth diagnosis. Low values for both suggest investigating idle gaps, synchronization or small operations.
5. Replay the mixed workload with arrivals independent of response speed. Count **goodput**, successful completions per second meeting the specified deadlines. At 1,000 completions/s with 65% meeting both targets, goodput is 650/s. At 900 with 95% passing it is 855/s. Compare rejections and interruptions too.

## 10. Notebook page

> **Prefill.** Known prompt rows can share a weight tile within each layer. Causal masking prevents future information leaking backward. Large row counts give many operations per byte, so dense arithmetic often limits speed. The last row predicts output 1.
>
> **Decode.** The next input depends on the previous choice. Each ordinary stream contributes one fresh row per step. Weights are large and the step also reads prior K and V. With few streams, moving those bytes often takes longer than the arithmetic.
>
> **Batch versus context.** More independent rows spread weight traffic across outputs. Longer history adds private KV traffic. More users can improve total output while making each user wait longer.
>
> **Test.** Count operations and transferred bytes. Compare operations / bytes with peak operations per second / bytes per second. Check the measurement against real execution.

**Reproduce these four lines from memory.**

~~~text
Fresh rows          = sum of fresh prompt lengths, or one per active ordinary decoder
Dense matrix work   ≈ 2 × fresh rows × input width × output width
KV bytes            = 2 × layers × KV heads × head width × bytes per element × positions
Ideal time floor    = max(operations / compute rate, bytes / bandwidth)
~~~

### Related wiki reading

- [[prefill-and-decode|Prefill and Decode]] and [[self-attention|Self-Attention]] explain the sequence dependency.
- [[kv-cache|KV Cache]] and [[paged-attention|PagedAttention]] cover memory sizing and allocation.
- [[continuous-batching|Continuous Batching]] and [[inference-parallelism|Inference Parallelism]] cover scheduling and placement.
- [[llm-serving-platform-design|LLM Serving Platform Design]] puts the calculations into a service design.

### Risks and trade-offs in plain words

| Decision or risk | Why it matters | What to do about it |
|---|---|---|
| Treat every prompt as compute-bound | Short or mostly cached prompts may have too few fresh rows to reuse weights efficiently. | Count fresh rows and measure prompt time by length. |
| Fill every available sequence slot | Histories grow during generation. A batch that fits now can run out of memory later. | Reserve growth room and monitor the tightest device. |
| Maximize generated tokens per second | More total output can come with longer pauses for each reader. | Set first-token and gap targets and count successful requests meeting both. |
| Buy faster arithmetic for slow generation | Small batches may spend most of each step reading weights or history. | Measure memory traffic and compare bandwidth, precision and batching options. |
| Split prompt processing from generation | Moving the state for one 8,192-token prompt can take over 50 ms on the example link. | Compare both startup time and the first output gap under equal cost and load. |
