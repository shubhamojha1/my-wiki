---
title: "Wiki Index"
type: index
tags: []
created: 2026-04-05
---

# LLM Wiki

A persistent knowledge base for LLM inference systems and distributed databases.

## Sources

- [[event-driven-architecture-intro|Event-Driven Architecture (EDA): A Complete Introduction]] — Confluent: comprehensive EDA guide covering patterns, tech stack, advantages (2026)
- [[peer-to-peer-networks|Peer-To-Peer Networks: Features, Pros, and Cons]] — Spiceworks: P2P network architecture, features, trade-offs, and applications (2023)
- [[system-design-top-15-trade-offs|System Design: Top 15 Trade-Offs]] — AlgoMaster: catalog of 15 fundamental system design trade-offs with examples (2024)
- [[vertical-vs-horizontal-scaling|System Design: Vertical vs Horizontal Scaling]] — AlgoMaster: detailed guide on scaling up vs scaling out, pros/cons, decision framework (2024)
- [[wiki/sources/concurrency-vs-parallelism|Concurrency vs Parallelism]] — AlgoMaster: distinguishing managing multiple tasks from executing simultaneously, with examples and code (2024)
- [[long-polling-vs-websockets|Long Polling vs WebSockets]] — AlgoMaster: comparing real-time communication techniques with decision framework and alternatives (2025)
- [[batch-vs-stream-processing|Batch vs Stream Processing - What's the Difference?]] — AlgoMaster: batch and stream processing workflows, challenges, frameworks, and decision guidance (2024)
- [[stateful-vs-stateless-architecture|Stateful vs. Stateless Architecture]] — AlgoMaster: comparing stateful and stateless designs with patterns, trade-offs, and hybrid approach (2025)
- [[strong-vs-eventual-consistency|Strong vs. Eventual Consistency]] — AlgoMaster: consistency models, replication lag mechanics, client-centric variants, and decision framework (2025)

- [[algomaster-osi-model|OSI Model]] — AlgoMaster: 7-layer network framework, encapsulation (2026)
- [[IP Address]] — AlgoMaster: IPv4, IPv6, CIDR, subnetting, NAT (2026)
- [[DNS]] — AlgoMaster: domain name resolution, DNS records, caching (2026)
- [[algomaster-proxy-vs-reverse-proxy|Proxy vs Reverse Proxy]] — AlgoMaster: forward proxy, reverse proxy, load balancing (2026)
- [[algomaster-http-https|HTTP and HTTPS]] — AlgoMaster: HTTP methods, TLS handshake, HTTP/2, HTTP/3 (2025)
- [[algomaster-tcp-vs-udp|TCP vs UDP]] — AlgoMaster: TCP reliable vs UDP fast (2025)
- [[algomaster-load-balancing-algorithms|Load Balancing Algorithms]] — AlgoMaster: round robin, least connections, health checks (2024)
- [[Checksums]] — AlgoMaster: CRC, MD5, SHA, error detection (2025)
- [[algomaster-pub-sub|Publish-Subscribe (Pub/Sub)]] — AlgoMaster: async messaging, broker, topics (2026)
- [[algomaster-message-queues|Message Queues]] — AlgoMaster: broker, P2P/Pub/Sub/DLQ, async processing (2025)
- [[Change Data Capture (CDC)]] — AlgoMaster: timestamp/trigger/log-based CDC, Debezium, Kafka (2025)
- [[algomaster-api|API]] — AlgoMaster: APIs, REST, GraphQL, gRPC (2025)
- [[API Gateway]] — AlgoMaster: central entry point, rate limiting (2024)
- [[algomaster-rest-vs-graphql|REST vs GraphQL]] — AlgoMaster: REST vs GraphQL comparison (2025)
- [[kafka-paper|Kafka: A Distributed Messaging System for Log Processing]] — Summary of the original Kafka paper from LinkedIn (2011)
- [[gpt3-paper|Language Models are Few-Shot Learners (GPT-3)]] — The GPT-3 paper demonstrating scaling improves few-shot learning (2020)
- [[mixu-distributed-systems-book|Distributed Systems: for fun and profit]] — Mixu's comprehensive intro to distributed systems fundamentals
- [[cs179_2026_lec01|CS 179: Introduction to GPU Programming - Lecture 1]] — Caltech course intro covering GPU architecture, CUDA, and parallel computing fundamentals
- [[cs179_2026_lec02|CS 179: Intro to SIMD and GPU Internals - Lecture 2]] — GPU internals: SIMD vs SIMT, thread hierarchy, warp divergence, streaming multiprocessors
- [[cs179_recitation01|CS179 Recitation 1 - GPU Overview and Prefix Sum]] — Recitation covering RTX 5090, prefix sum algorithm, VS Code remote setup
- [[gpu-deep-learning-guide|Best GPUs for Deep Learning in 2023]] — Tim Dettmers' comprehensive guide on GPU specs, Tensor Cores, precision formats, and recommendations
- [[cs179_2026_lec04|CS 179: GPU Memory Systems - Lecture 4]] — GPU memory hierarchy, coalescing, bank conflicts, register spilling, computational intensity
- [[cs179_2026_lec05|CS 179: Synchronization and ILP - Lecture 5]] — CUDA synchronization, atomic operations, ILP, warp scheduler, occupancy, floating point precision
- [[cs179_2026_lec06|CS 179: Matrix Transpose Optimization - Lecture 6]] — GPU matrix transpose using tiling, shared memory, and coalesced access
- [[wiki/sources/flash-attention|FlashAttention: Fast and Memory-Efficient Exact Attention with IO-Awareness]] — Stanford paper: IO-aware exact attention with tiling and recomputation, 3-7x speedup
- [[wiki/sources/flash-attention-2|FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning]] — Tri Dao 2023: 2x faster than FlashAttention, 73% theoretical max, Split-Q warp partitioning
- [[wiki/sources/flash-attention-3|FlashAttention-3: Fast and Accurate Attention with Asynchrony and Low-precision]] — Tri Dao 2024: 740 TFLOPs/s (75% util), FP8 ~1.2 PFLOPs/s, warp specialization, GEMM-softmax overlap
- [[halp-youtube-cdn|HALP: Heuristic Aided Learned Preference Eviction Policy for YouTube CDN]] — Google: 9.1% byte miss reduction, 1.8% CPU overhead, impact distribution analysis
- [[Dynamo Amazon's Highly Available Key-Value Store|Dynamo: Amazon's Highly Available Key-Value Store]] — SOSP 2007: eventual consistency, vector clocks, sloppy quorum, hinted handoff
- [[cmu_15-445_lec01|CMU 15-445: Relational Model & Algebra - Lecture 1]] — CMU database systems intro: relational model, relational algebra, SQL fundamentals
- [[cmu_15-445_lec02|CMU 15-445: Modern SQL - Lecture 2]] — Modern SQL: aggregates, GROUP BY, window functions, CTEs, recursive CTEs
- [[cmu_15-445_lec03|CMU 15-445: Database Storage I - Lecture 3]] — Disk-oriented DBMS architecture, database pages, heap files, storage manager, buffer pool
- [[cmu_15-445_lec04|CMU 15-445: Memory Management & Buffer Pools - Lecture 4]] — Buffer pool organization, page table, replacement policies, memory-mapped I/O
- [[cmu_15-445_lec05|CMU 15-445: Database Storage II - Lecture 5]] — Slotted pages, index-organized tables, log-structured storage, B+Tree
- [[cmu_15-445_lec06|CMU 15-445: Storage Models & Compression - Lecture 6]] — Row stores vs column stores, OLTP vs OLAP, compression techniques
- [[cmu_15-445_lec07|CMU 15-445: Hash Tables - Lecture 7]] — Static and dynamic hash tables: linear probe, chained, extendible, linear hashing
- [[cmu_15-445_lec08|CMU 15-445: B+Tree Indexes - Lecture 8]] — B+Tree properties, node structure, insert/delete, composite indexes
- [[cmu_15-445_lec09|CMU 15-445: Indexes & Filters II - Lecture 9]] — Advanced index topics: inverted index, vector index, partial/covering indexes
- [[cmu_15-445_lec10|CMU 15-445: Index Concurrency Control - Lecture 10]] — Latches vs locks, reader-writer latch, latch crabbing protocol
- [[cmu_15-445_lec11|CMU 15-445: Query Processing - Lecture 11]] — Query plans, execution models, sequential scan, index scan
- [[cmu_15-445_lec12|CMU 15-445: Join Algorithms - Lecture 12]] — Nested loop, sort-merge, hash join algorithms
- [[deep-learning-survey-2023|A Survey of Deep Learning: From Activations to Transformers]] — Survey: activations, normalization, transformers, self-supervised learning
- [[scalable-systems-architecture|Introduction to Architecting Systems for Scale]] — Will Larson (Digg/Yahoo!): load balancing, caching, offline processing, platform layer
- [[wiki/sources/rest-api-design-best-practices|REST API Design Best Practices]] — Abdul Rafee Wahab: 13 best practices for REST API design (2021)
- [[algomaster-rate-limiting-algorithms|AlgoMaster: Rate Limiting Algorithms]] — AlgoMaster: 5 algorithms with code (Token Bucket, Leaky Bucket, Fixed/Sliding Window) (2024)
- [[algomaster-idempotency|AlgoMaster: Idempotency]] — AlgoMaster: idempotent operations, keys, deduplication stores (2024)
- [[algomaster-webhooks|AlgoMaster: Webhooks]] — AlgoMaster: event-driven push notifications, receiver setup, scalable pipeline (2025)
- [[algomaster-classes-and-objects|Classes and Objects]] — AlgoMaster: classes as blueprints, objects as instances, practical order management example
- [[oop-concepts-guide|12 OOP Concepts Every Developer Should Know]] — AlgoMaster: 12 OOP concepts covering building blocks, four pillars, and object relationships
- [[algomaster-enums|Enums]] — AlgoMaster: enumerations with properties/methods, state machine pattern for order processing
- [[algomaster-interfaces|Interfaces]] — AlgoMaster: contracts, payment gateway and notification service examples, SOLID principles
- [[Encapsulation]] — AlgoMaster: access modifiers, getters/setters, BankAccount and PaymentProcessor examples
- [[Abstraction]] — AlgoMaster: abstract classes, interfaces, public APIs, media player example
- [[Inheritance]] — AlgoMaster: extends, notification system example, method overriding
- [[Polymorphism]] — AlgoMaster: overloading vs overriding, runtime vs compile-time
- [[algomaster-association|AlgoMaster: Association]] — AlgoMaster: "knows-about" relationships, UML, multiplicity types, hospital example
- [[algomaster-aggregation|AlgoMaster: Aggregation]] — AlgoMaster: "has-a" with independent parts, UML hollow diamond
- [[algomaster-dependency|AlgoMaster: Dependency]] — AlgoMaster: temporary "uses-a", UML dashed arrow
- [[algomaster-composition|AlgoMaster: Composition]] — AlgoMaster: strong "owns-a" with dependent lifecycle, UML filled diamond
- [[algomaster-dry|AlgoMaster: DRY Principle]] — AlgoMaster: "don't repeat yourself", single source of truth
- [[algomaster-yagni|AlgoMaster: YAGNI Principle]] — AlgoMaster: "you aren't gonna need it", build for now not later
- [[algomaster-kiss|AlgoMaster: KISS Principle]] — AlgoMaster: "keep it simple", avoid over-engineering
- [[algomaster-solid-principles|AlgoMaster: SOLID Principles]] — AlgoMaster: SRP, OCP, LSP, ISP, DIP with code examples
- [[algomaster-scalability|AlgoMaster: Scalability]] — AlgoMaster: vertical vs horizontal scaling, stateless services, load balancing
- [[algomaster-availability|AlgoMaster: Availability]] — AlgoMaster: redundancy, active-active, circuit breakers
- [[algomaster-reliability|AlgoMaster: Reliability]] — AlgoMaster: fault tolerance, graceful degradation
- [[algomaster-spof|AlgoMaster: Single Point of Failure (SPOF)]] — AlgoMaster: eliminating SPOFs, redundancy strategies
- [[algomaster-latency-throughput|AlgoMaster: Latency vs Throughput vs Bandwidth]] — AlgoMaster: delay vs volume vs capacity
- [[algomaster-consistent-hashing|AlgoMaster: Consistent Hashing]] — AlgoMaster: hash ring, virtual nodes, minimal remapping
- [[algomaster-cap-theorem|AlgoMaster: CAP Theorem]] — AlgoMaster: C/A/P tradeoff, CP vs AP systems
- [[druva-failover|Druva: Failover]] — Druva: heartbeat, active-active vs active-passive, clusters
- [[cockroachdb-fault-tolerance|CockroachDB: Fault Tolerance]] — CockroachDB: quorum, replication factor, automatic recovery
- [[algomaster-introduction-to-concurrency|algomaster-Introduction to Concurrency]] — AlgoMaster: concurrency fundamentals, benefits, challenges (2026)
- [[algomaster-concurrency-vs-parallelism|algomaster-Concurrency vs Parallelism]] — AlgoMaster: restaurant analogy, levels of parallelism (2026)
- [[algomaster-processes-vs-threads|algomaster-Processes vs Threads]] — AlgoMaster: context switching, fault isolation (2026)
- [[algomaster-thread-lifecycle-and-states|algomaster-Thread Lifecycle and States]] — AlgoMaster: NEW, RUNNABLE, BLOCKED, WAITING, TERMINATED (2026)
- [[algomaster-osi-model|OSI Model]] — AlgoMaster: 7-layer framework, encapsulation, OSI vs TCP/IP (2026)
- [[algomaster-race-conditions-and-critical-sections|algomaster-Race Conditions and Critical Sections]] — AlgoMaster: read-modify-write, check-then-act (2026)
- [[algomaster-websockets|AlgoMaster: WebSockets]] — AlgoMaster: full-duplex real-time protocol, handshake, use cases (2024)
- [[algomaster-client-server-architecture|AlgoMaster: Client-Server Architecture]] — AlgoMaster: computing model, tiers (1T to NT), scaling techniques (2025)
- [[hashmap-microservices-architecture|Hashmap: The What, Why, and How of a Microservices Architecture]] — Hashmap: microservices definition, benefits, 8-key implementation framework (2018)
- [[algomaster-serverless-architecture|AlgoMaster: Serverless Architecture]] — AlgoMaster: serverless/FaaS model, benefits, challenges, use cases, best practices (2026 draft)
- [[aws-caching-overview|AWS Caching Overview]] — AWS: 5-layer caching stack, ElastiCache, CloudFront, Route 53 (2026)
- [[system-design-primer-cache|System Design Primer: Cache]] — Donne Martin: 5 cache locations, 2 caching levels, 4 update strategies (2026)
- [[http-caching-in-depth-part-1|HTTP Caching In-Depth Part 1]] — Léo Jacquemin: 3 HTTP caching actors, latency bottleneck, request anatomy (2018)
- [[http-caching-in-depth-part-2|HTTP Caching: Cache-Control & Vary]] — Léo Jacquemin: cache-control directives, Vary header, 4-outcome decision tree (2019)
- [[two-hard-things|Two Hard Things]] — Martin Fowler: Phil Karlton's "cache invalidation and naming things" quote (2009)
- [[cache-invalidation-strategies|Cache Invalidation Strategies]] — CoVaib DeepLearn: purge/ban, 6 strategies, 3 advanced patterns, stampede (2025)
- [[fb-live-video-broadcasting|Broadcasting Live Video to Millions]] — Facebook Engineering: multi-layer edge cache, request coalescing, thundering herd, RTMP (2015)
- [[rfc-2308-dns-negative-caching|RFC 2308: DNS NCACHE]] — Standards Track: negative caching of DNS queries, NXDOMAIN/NODATA, SOA MINIMUM field (1998)
- [[algomaster-acid-transactions|AlgoMaster: ACID Transactions]] — Ashish Pratap Singh: atomicity, consistency, isolation, durability, WAL, MVCC (2025)
- [[algomaster-sql-vs-nosql|AlgoMaster: SQL vs NoSQL]] — Ashish Pratap Singh: 7 differences across data model, schema, scalability, query, transactions, performance, use cases (2025)
- [[algomaster-indexing|AlgoMaster: Indexing]] — Ashish Pratap Singh: database indexes overview, types, B-Tree/Hash/Bitmap data structures, best practices (2025)
- [[algomaster-scaling-database|AlgoMaster: How to Scale a Database]] — Ashish Pratap Singh: 8 strategies (vertical scaling, indexing, sharding, vertical partitioning, caching, replication, materialized views, denormalization) (2024)
- [[algomaster-15-db-types|AlgoMaster: 15 Types of Databases]] — Ashish Pratap Singh: relational, key-value, document, graph, wide-column, in-memory, time-series, OODB, search, spatial, blob, ledger, hierarchical, vector, embedded (2024)
- [[algomaster-bloom-filters|AlgoMaster: Bloom Filters]] — Ashish Pratap Singh: probabilistic data structure, bit array, k hash functions, false positives, applications (2025)
- [[mongodb-atlas-architecture|MongoDB Atlas Architecture Center]] — MongoDB's Well-Architected Framework: 5 pillars, replica sets, auto-scaling, high availability, DR (2026)
- [[algomaster-heartbeats|AlgoMaster: Heartbeats in Distributed Systems]] — Ashish Pratap Singh: push/pull heartbeats, failure detection, frequency/timeout trade-offs, split-brain (2024)
- [[algomaster-service-discovery|AlgoMaster: Service Discovery in Distributed Systems]] — Ashish Pratap Singh: service registry, self/sidecar/orchestrator registration, client-side vs server-side discovery (2024)
- [[medium-consensus-distributed-system|Consensus in Distributed System]] — Bhattacharjee & Mahapatra: consensus properties, crash vs Byzantine failures, pBFT, PoW/PoS (2023)
- [[kleppmann-distributed-locking|How to Do Distributed Locking]] — Martin Kleppmann: Redlock critique, fencing tokens, process pause problem, efficiency vs correctness locks (2016)
- [[highscalability-gossip|Gossip Protocol Explained]] — NK: anti-entropy/rumor-mongering/aggregation models, push/pull strategies, fanout, real-world uses (Cassandra, Consul, Dynamo, S3) (2023)
- [[medium-circuit-breaker|Circuit Breaker Pattern (Design Patterns for Microservices)]] — Hasitha Subhashana: 3 states (closed/open/half-open), cascading failure prevention, threshold-based tripping (2021)
- [[gcp-disaster-recovery|Google Cloud: What Is Disaster Recovery?]] — GC: DR planning, 3-2-1 rule, BaaS/DRaaS/snapshots/virtual DR, RTO/RPO, 5-step DR process
- [[dynatrace-distributed-tracing|Dynatrace: What Is Distributed Tracing?]] — Trace IDs, spans, observability pillars, head-based vs tail-based sampling, MTTD/MTTR (2026)
- [[hellointerview-distributed-rate-limiter|Design a Distributed Rate Limiter]] — Hello Interview: API-gateway rate limiter with token bucket, Redis/Lua atomicity, sharding, fail-closed policy, latency, hot keys, and dynamic config (2026)
- [[hellointerview-api-design|API Design for System Design Interviews]] — Hello Interview: protocol choice (REST/GraphQL/gRPC), pagination, versioning, authentication/authorization basics (2026)
- [[hellointerview-caching|Caching for System Design Interviews]] — Hello Interview: cache locations, architectures, eviction policies, hot keys, 5-step interview approach (2026)
- [[hellointerview-sharding|Sharding in System Design Interviews]] — Hello Interview: shard key selection, distribution strategies, celebrity problem, cross-shard transaction consistency (2026)
- [[hellointerview-data-modeling|Data Modeling for System Design Interviews]] — Hello Interview: default-to-SQL framework, three-factor schema design driver, interview checklist (2026)
- [[harness-engineering-lecture-01-strong-models-dont-mean-reliable-execution|Lecture 01. Strong Models Don't Mean Reliable Execution]] — Learn Harness Engineering: model capability vs. execution reliability, five failure modes, Anthropic/OpenAI case studies (2026)
- [[harness-engineering-lecture-02-what-a-harness-actually-is|Lecture 02. What a Harness Actually Is]] — Learn Harness Engineering: five-subsystem harness model (instruction/tool/environment/state/feedback), tool survey, staged 20%->100% case study (2026)
- [[harness-engineering-lecture-03-repository-as-system-of-record|Lecture 03. Making the Repository the Single Source of Truth]] — Learn Harness Engineering: repo as system of record, knowledge visibility gap, fresh session test, ACID-based agent state management, 30-microservice case study (2026)
- [[harness-engineering-lecture-04-split-instructions-across-files|Lecture 04. Split Instructions Across Files]] — Learn Harness Engineering: instruction bloat, lost-in-the-middle effect, entry file + topic docs split, SaaS 45%->72% case study (2026)
- [[harness-engineering-lecture-05-keeping-context-alive-across-sessions|Lecture 05. Keeping Context Alive Across Sessions]] — Learn Harness Engineering: rebuild cost, drift, compaction vs reset, decision logs, harness initialization flow, 78% rebuild-time reduction case study (2026)
- [[harness-engineering-lecture-06-initialize-before-every-work-session|Lecture 06. Make the Agent Initialize Before Every Work Session]] — Learn Harness Engineering: dedicated initialization phase vs. implementation, unverified accumulation, startup readiness checklist, Anthropic 31% case study (2026)
- [[harness-engineering-lecture-07-draw-clear-task-boundaries|Lecture 07. Draw Clear Task Boundaries for Agents]] — Learn Harness Engineering: overreach/under-finish, WIP=1, completion evidence, scope surface, REST API 37.5%->87.5% case study (2026)
- [[harness-engineering-lecture-08-feature-lists-as-harness-primitives|Lecture 08. Use Feature Lists to Constrain What the Agent Does]] — Learn Harness Engineering: feature lists as harness primitives, documents vs. primitives, feature state machine, 45% completion-rate case study (2026)
- [[harness-engineering-lecture-09-preventing-premature-victory-declarations|Lecture 09. Preventing Agents from Declaring Victory Too Early]] — Learn Harness Engineering: confidence calibration bias, three-layer termination validation, worker/checker separation, password-reset case study (2026)
- [[harness-engineering-lecture-10-only-full-pipeline-run-counts|Lecture 10. Only a Full Pipeline Run Counts as Real Verification]] — Learn Harness Engineering: component boundary defects, architectural boundary enforcement, review feedback promotion, Electron 0/5->5/5 case study (2026)
- [[harness-engineering-lecture-11-making-runtime-observable|Lecture 11. Making the Agent's Runtime Observable]] — Learn Harness Engineering: layered observability, task traces, sprint contracts, evaluator rubrics, Anthropic DAW case study (2026)
- [[harness-engineering-lecture-12-leave-a-clean-handoff|Lecture 12. Leave a Clean Handoff at the End of Every Session]] — Learn Harness Engineering: five-condition clean state, cleanup loops, quality documents, harness simplification, 12-week longitudinal case study (2026)
- [[algomaster-abstraction|Abstraction]] — AlgoMaster: hiding implementation details behind a simple interface (OOP)
- [[algomaster-encapsulation|Encapsulation]] — AlgoMaster: bundling state with behavior and restricting direct access (OOP)
- [[algomaster-inheritance|Inheritance]] — AlgoMaster: IS-A relationships and code reuse via subclasses (OOP)
- [[algomaster-polymorphism|Polymorphism]] — AlgoMaster: one interface, many implementations; overloading vs overriding (OOP)
- [[algomaster-api-gateway|API Gateway]] — AlgoMaster: single entry point acting as reverse proxy for cross-cutting concerns
- [[algomaster-cdc|Change Data Capture (CDC)]] — AlgoMaster: capturing inserts/updates/deletes and streaming them downstream
- [[algomaster-checksums|Checksums]] — AlgoMaster: detecting data corruption with derived check values
- [[algomaster-dns|DNS]] — AlgoMaster: how domain names are resolved to IP addresses
- [[algomaster-ip-address|IP Address]] — AlgoMaster: IPv4/IPv6 addressing, subnetting and CIDR, public vs private, routing
- [[algomaster-sharding|AlgoMaster: Sharding]] — AlgoMaster: partitioning data across database nodes
- [[redis-cluster-architecture|Redis Cluster: Architecture, Replication, Sharding and Failover]] — Sajal Jain (2019): hash slots, replicas, failover
- [[redis-data-replication|Redis: Data Replication Explained]] — Paula Dallabetta: Redis primary-replica replication

## Entities

- [[mongodb-atlas|MongoDB Atlas]] — Fully managed multi-cloud MongoDB service
- [[apache-kafka|Apache Kafka]] — The open-source distributed messaging system that evolved from the paper; core event broker for EDA
- [[apache-flink|Apache Flink]] — Open-source stream processing framework for event-time and stateful computations
- [[Confluent]] — Managed data streaming platform built on Kafka and Flink
- [[Redis]] — In-memory data structure store, used as cache/database
- [[redis-cluster|Redis Cluster]] — Redis distributed implementation with sharding and failover
- [[Dynamo]] — Amazon's highly available key-value store (eventual consistency)
- [[Paxos]] — Classic consensus algorithm (Lamport)
- [[Raft]] — Understandable consensus algorithm (Ongaro & Ousterhout 2013)
- [[ZAB]] — Zookeeper Atomic Broadcast protocol
- [[two-phase-commit|Two-Phase Commit]] — Distributed atomic commit protocol
- [[GPT-3]] — 175B parameter language model from OpenAI that pioneered few-shot learning
- [[OpenAI]] — AI research company that built GPT-3
- [[andy-pavlo|Andy Pavlo]] — CMU professor teaching 15-445 Database Systems
- [[SQLite]] — Single-file embedded database using heap file organization
- [[CUDA]] — NVIDIA's parallel computing platform for GPU programming
- [[H100]] — Hopper architecture data center GPU, fastest for deep learning
- [[A100]] — Ampere data center GPU, workhorse for enterprise deep learning
- [[rtx-4090|RTX 4090]] — Ada Lovelace consumer flagship, best single-GPU for individuals
- [[rtx-3090|RTX 3090]] — Ampere consumer flagship, popular for 24GB VRAM
- [[LRB]] — Learning Relaxed Belady: learned cache eviction using regression
- [[ARC]] — Adaptive Replacement Cache: balances recency and frequency
- [[Adaptive-TinyLFU]] — Frequency-based cache algorithm
- [[B-LRU]] — LRU with Bloom filter admission control
- [[BERT]] — Bidirectional encoder transformer from Google
- [[will-larson|Will Larson]] — Engineer, author of "An Elegant Puzzle" and "Staff Engineer"
- [[HAProxy]] — Open-source software load balancer
- [[Memcached]] — In-memory key-value cache
- [[RabbitMQ]] — Message broker implementing AMQP
- [[Hadoop]] — Distributed data processing framework with MapReduce
- [[ashish-pratap-singh|Ashish Pratap Singh]] — Educator running AlgoMaster.io for LLD interview preparation
- [[abdul-rafee-wahab|Abdul Rafee Wahab]] — Software architect, REST API design best practices author
- [[amazon-elasticache|Amazon ElastiCache]] — Managed Redis/Memcached caching service on AWS
- [[amazon-cloudfront|Amazon CloudFront]] — Global CDN service on AWS
- [[amazon-route-53|Amazon Route 53]] — Cloud DNS web service on AWS
- [[martin-fowler|Martin Fowler]] — Software engineer, author of Refactoring, popularized the "two hard things" quote
- [[hello-interview|Hello Interview]] — Interview-preparation publisher of system design problem breakdowns
- [[ZooKeeper]] — Distributed coordination service for configuration, watches, leader election, and coordination
- [[learn-harness-engineering|Learn Harness Engineering]] — Lecture series on making coding agents reliable via harness design
- [[walking-labs|Walking Labs]] — Publisher/host of the Learn Harness Engineering lecture series
- [[Anthropic]] — AI company; source of the planner/generator/evaluator harness case study
- [[claude-sonnet|Claude Sonnet]] — Model family used in the lecture's API-endpoint harness example
- [[Codex]] — OpenAI's coding agent; reference point for harness engineering, git worktrees, observability
- [[SWE-bench]] — Benchmark for coding agents on real GitHub-issue tasks
- [[Cursor]] — AI-assisted code editor; `.cursorrules` instructions, weak state management across IDE sessions
- [[AutoGPT]] — Cautionary example of missing state management causing context accumulation and loops
- [[Debezium]] — Open-source CDC platform for streaming database changes to Kafka


## Concepts

- [[graph-neural-network|Graph Neural Network]] — Deep learning on graph-structured data
- [[message-passing|Message Passing]] — Core GNN aggregation mechanism
- [[graph-convolution|Graph Convolution]] — Convolution on graphs (spectral/spatial)
- [[graph-attention|Graph Attention]] — Attention mechanism on graphs

## Observability

- [[distributed-tracing|Distributed Tracing]] — End-to-end request tracking across microservices via trace IDs and spans

## Disaster Recovery

- [[disaster-recovery|Disaster Recovery]] — Restoring IT infrastructure after disaster events, 5-step planning, 3-2-1 rule
- [[failover|Failover]] — Switching from a failed primary to a standby to keep the service running
- [[single-point-of-failure|Single Point of Failure (SPOF)]] — A component whose failure takes down the whole system

## Concurrency Concepts

- [[processes-vs-threads|Processes vs Threads]] — Isolation vs shared memory, cost of context switches
- [[thread-lifecycle|Thread Lifecycle]] — States a thread moves through from creation to termination
- [[race-conditions|Race Conditions]] — Bugs caused by timing-dependent interleaving of threads
- [[critical-sections|Critical Sections]] — Code touching shared mutable state that only one thread may run at a time
- [[thread-safety|Thread Safety]] — Code that stays correct under concurrent access

## Microservices Patterns

- [[circuit-breaker-pattern|Circuit Breaker Pattern]] — Fail-fast pattern preventing cascading failures via 3-state proxy

## Distributed Systems Mechanisms

- [[service-discovery|Service Discovery]] — Dynamic service-to-service communication without hardcoded addresses
- [[Consensus]] — Agreement on common values across non-faulty nodes
- [[byzantine-failure|Byzantine Failure]] — Arbitrary/malicious node behavior in distributed systems
- [[practical-byzantine-fault-tolerance|Practical Byzantine Fault Tolerance]] — Consensus algorithm tolerating Byzantine faults
- [[distributed-lock|Distributed Lock]] — Exclusive access guarantees across nodes
- [[fencing-token|Fencing Token]] — Monotonically increasing numbers for safe lock usage
- [[Redlock]] — Redis-based distributed lock algorithm (controversial)

- [[Heartbeat]] — Periodic health signals between nodes for failure detection

## Probabilistic Data Structures

- [[bloom-filter|Bloom Filter]] — Space-efficient probabilistic set membership with false positives
- [[counting-bloom-filter|Counting Bloom Filter]] — Bloom filter variant with counter-based deletion support

## Database Type Concepts

- [[key-value-store|Key-Value Store]] — Simple key-value pairs for high-throughput lookups
- [[graph-database|Graph Database]] — Nodes, edges, and traversals for connected data
- [[wide-column-store|Wide-Column Store]] — Dynamic column schema for large-scale distributed storage
- [[in-memory-database|In-Memory Database]] — RAM-resident database for microsecond latency
- [[time-series-database|Time-Series Database]] — Append-heavy storage for timestamped data points
- [[object-oriented-database|Object-Oriented Database]] — Objects with attributes and methods, OOP-native
- [[blob-datastore|Blob Datastore]] — Large unstructured binary data (images, videos, backups)
- [[ledger-database|Ledger Database]] — Immutable append-only records with cryptographic chaining
- [[hierarchical-database|Hierarchical Database]] — Tree-structured parent-child records
- [[embedded-database|Embedded Database]] — In-process database with zero configuration

## Database Scaling Concepts

- [[vertical-partitioning|Vertical Partitioning]] — Splitting tables by column access frequency
- [[materialized-view|Materialized View]] — Pre-computed, disk-stored query results
- [[data-denormalization|Data Denormalization]] — Intentional redundancy to avoid joins

## Replication Concepts

- [[data-replication|Data Replication]] — Keeping copies of data synced across locations
- [[transactional-replication|Transactional Replication]] — Real-time ordered change streaming
- [[snapshot-replication|Snapshot Replication]] — Point-in-time data copy
- [[merge-replication|Merge Replication]] — Independent concurrent writes reconciled
- [[key-based-replication|Key-Based Replication]] — Timestamp/ID incremental replication
- [[full-replication|Full Replication]] — Complete dataset to all replicas
- [[partial-replication|Partial Replication]] — Subset of data per region/workload
- [[active-active-geo-distribution|Active-Active Geo Distribution]] — Multi-master with CRDTs
- [[replication-lag|Replication Lag]] — Staleness window in async replication
- [[rpo-rto|RPO and RTO]] — Disaster recovery metrics

## Sharding Concepts

- [[database-sharding|Database Sharding]] — Horizontal scaling via independent shards across servers
- [[shard-key|Shard Key]] — Attribute determining shard placement
- [[hash-based-sharding|Hash-Based Sharding]] — Hash function distributes data evenly
- [[range-based-sharding|Range-Based Sharding]] — Contiguous value ranges per shard
- [[geo-based-sharding|Geo-Based Sharding]] — Geographic region placement
- [[directory-based-sharding|Directory-Based Sharding]] — Lookup table mapping keys to shards
- [[cross-shard-query|Cross-Shard Query]] — Query spanning multiple shards
- [[data-rebalancing|Data Rebalancing]] — Redistributing data across shards
- [[saga-pattern|Saga Pattern]] — Cross-shard/cross-service transaction consistency via compensating local transactions, avoiding 2PC's blocking cost

## Index Concepts

- [[database-index|Database Index]] — Core concept: lookup structure for fast data retrieval
- [[primary-index|Primary Index]] — Auto-created index on primary key
- [[dense-index|Dense Index]] — Entry for every search key value
- [[sparse-index|Sparse Index]] — Entry for some search key values
- [[bitmap-index|Bitmap Index]] — Binary array index for low-cardinality columns
- [[hash-index|Hash Index]] — Hash-function-based index for exact-match lookups
- [[filtered-index|Filtered Index]] — Index on a subset of rows
- [[function-based-index|Function-Based Index]] — Index on expression/function result
- [[full-text-index|Full-Text Index]] — Index for efficient text search
- [[spatial-index|Spatial Index]] — Index for geographical/geometric data

## Event-Driven Architecture

- [[event-driven-architecture|Event-Driven Architecture]] — Software design pattern for real-time event detection, processing, and reaction
- [[Event Sourcing]] — Recording state changes as immutable event sequences
- [[CQRS]] — Command Query Responsibility Segregation: separating read and write operations
- [[event-driven-microservices|Event-Driven Microservices]] — Microservices communicating asynchronously through events

## Concepts (Distributed Systems)

- [[distributed-commit-log|Distributed Commit Log]] — The append-only, ordered data structure underlying Kafka's architecture
- [[pub-sub-messaging|Pub/Sub Messaging]] — The publish-subscribe pattern that Kafka implements
- [[log-aggregation|Log Aggregation]] — The original use case that motivated Kafka at LinkedIn
- [[Change Data Capture (CDC)]] — Track and stream database changes in real time
- [[redis-sentinel|Redis Sentinel]] — Redis monitoring and automatic failover system
- [[hash-slot|Hash Slot]] — Redis Cluster's 16,384-slot partitioning mechanism
- [[few-shot-learning|Few-Shot Learning]] — Paradigm where models learn from examples in the prompt without fine-tuning
- [[wiki/concepts/in-context-learning|In-Context Learning]] — Mechanism enabling few-shot learning via attention to examples
- [[emergent-abilities|Emergent Abilities]] — Capabilities that appear at scale without explicit training

## Distributed Systems Concepts

### Properties & Goals

- [[Scalability]] — Ability to handle growing work without degradation
- [[Availability]] — Proportion of time system is functioning
- [[Latency]] — Time between action and visible impact
- [[fault-tolerance|Fault Tolerance]] — Well-defined behavior when faults occur
- [[Partitioning]] — Dividing dataset across nodes
- [[replication-distributed|Replication (Distributed)]] — Copying data across multiple machines

### Models & Tradeoffs

- [[system-model|System Model]] — Assumptions about environment/facilities
- [[synchronous-system-model|Synchronous System Model]] — Known timing bounds
- [[asynchronous-system-model|Asynchronous System Model]] — No timing guarantees
- [[cap-theorem|CAP Theorem]] — Consistency/Availability/Partition tradeoff
- [[flp-impossibility|FLP Impossibility Result]] — Consensus impossible in async with failures
- [[consistency-model|Consistency Model]] — Contract between programmer and system

### Time & Ordering

- [[total-order|Total Order]] — Exact order for every element
- [[partial-order|Partial Order]] — Natural distributed systems state
- [[lamport-clocks|Lamport Clocks]] — Logical ordering without physical clocks
- [[vector-clocks|Vector Clocks]] — Accurate causal ordering
- [[failure-detector|Failure Detector]] — Timeout-based crash detection
- [[epoch-distributed|Epoch]] — Logical time period for consensus

### Replication & Consensus

- [[replication-sync|Synchronous Replication]] — Wait for all replicas
- [[replication-async|Asynchronous Replication]] — Replicate later
- [[primary-backup-replication|Primary-Backup Replication]] — Single master replication
- [[quorum-distributed|Quorum (Distributed)]] — Agreement from subset of nodes
- [[network-partition|Network Partition]] — Network link failure
- [[consensus-problem|Consensus Problem]] — Getting all nodes to agree

### Eventual & Weak Consistency

- [[eventual-consistency|Eventual Consistency]] — Replicas eventually agree
- [[CRDT]] — Convergent Replicated Data Types (guaranteed convergence)
- [[calm-theorem|CALM Theorem]] — Monotonic programs are eventually consistent
- [[bloom-language|Bloom Language]] — Language for disorderly programming
- [[gossip-protocol|Gossip Protocol]] — Probabilistic replica sync
- [[merkle-tree|Merkle Tree]] — Hierarchical hashes for efficient comparison
- [[consistent-hashing|Consistent Hashing]] — Key-to-node mapping that minimizes remapping

- [[wiki/queries/in-context-learning|What is In-Context Learning?]] — How LLMs learn from prompt examples without training
- [[gpu-computing|GPU Computing]] — Using GPUs for general-purpose parallel computation
- [[kernel-gpu|Kernel (GPU)]] — Parallel functions that execute across many GPU threads
- [[SIMD]] — Single Instruction, Multiple Data vector processing
- [[SIMT]] — Single Instruction, Multiple Threads (CUDA model)
- [[streaming-multiprocessor|Streaming Multiprocessor]] — GPU processing unit that executes warps
- [[warp-divergence|Warp Divergence]] — Performance issue when threads in a warp branch differently
- [[prefix-sum|Prefix Sum]] — Parallel algorithm for computing running sums (scan operation)
- [[tensor-cores|Tensor Cores]] — Specialized GPU hardware for efficient matrix multiplication
- [[memory-bandwidth|Memory Bandwidth]] — Critical metric for feeding data to Tensor Cores
- [[l2-cache|L2 Cache]] — On-chip GPU cache that speeds up memory access
- [[BF16]] — BrainFloat16, stable 16-bit format for deep learning
- [[TF32]] — TensorFloat32, NVIDIA's fast 19-bit format
- [[FP8]] — 8-bit float, emerging format for maximum speed
- [[sparse-network-training|Sparse Network Training]] — 2x speedup via structured sparsity on Ampere+
- [[memory-hierarchy|Memory Hierarchy (GPU)]] — Complete GPU memory types from registers to global memory
- [[memory-coalescing|Memory Coalescing]] — Optimizing global memory access patterns
- [[bank-conflicts|Bank Conflicts]] — Avoiding shared memory serialization
- [[register-spilling|Register Spilling]] — When registers overflow to slow local memory
- [[computational-intensity|Computational Intensity]] — Ratio of compute to memory I/O
- [[latency-throughput|Latency vs Throughput]] — CPU latency-optimized vs GPU throughput-optimized design
- [[cuda-synchronization|CUDA Synchronization]] — Block-level barriers (__syncthreads) and deadlock prevention
- [[atomic-operations|Atomic Operations]] — CUDA atomic intrinsics (atomicAdd, atomicCAS) for fine-grained sync
- [[instruction-dependencies|Instruction Dependencies]] — Sequential constraints that limit parallelism
- [[ILP]] — Instruction-level parallelism to hide latency
- [[warp-scheduler|Warp Scheduler]] — Hardware latency hiding via rapid warp switching
- [[warp|Warp (CUDA)]] — Group of 32 threads executing in lockstep
- [[shared-memory|Shared Memory (GPU)]] — Fast on-chip block-level memory with bank structure
- [[Occupancy]] — Active warps ratio for latency hiding
- [[floating-point-precision|Floating Point Precision]] — Numerical accuracy, associativity, and FP16/BF16 stability
- [[wiki/concepts/flash-attention|FlashAttention]] — IO-aware exact attention via tiling and recomputation
- [[IO-Awareness]] — Algorithm design accounting for memory hierarchy
- [[matrix-transpose|Matrix Transpose (GPU)]] — Optimizing matrix transpose to match memory copy bandwidth
- [[Tiling]] — Block-based computation for fast memory
- [[Recomputation]] — Trading compute for memory via gradient checkpointing
- [[block-sparse-attention|Block-Sparse Attention]] — Approximate attention via structured sparsity
- [[wiki/concepts/flash-attention-2|FlashAttention-2]] — Improved algorithm: Split-Q, sequence parallelization, reduced non-matmul FLOPs
- [[Split-Q]] — Warp partitioning scheme that eliminates synchronization overhead
- [[warp-specialization|Warp Specialization]] — Producer-consumer asynchrony exploiting TMA and WGMMA
- [[gemm-softmax-overlap|GEMM-Softmax Overlap]] — Pingpong scheduling to hide softmax latency under matmul
- [[fp8-attention|FP8 Attention]] — Low-precision attention with block quantization and incoherent processing
- [[cache-eviction|Cache Eviction Policy]] — Algorithms for removing data from cache (LRU, LFU, ARC, learned policies)
- [[pairwise-learning-to-rank|Pairwise Learning to Rank]] — Learning ranking via pairwise comparisons
- [[impact-distribution-analysis|Impact Distribution Analysis]] — Measuring algorithm impact in noisy production environments
- [[sloppy-quorum|Sloppy Quorum]] — Quorum variant that skips unavailable nodes
- [[hinted-handoff|Hinted Handoff]] — Failure handling: temporarily store replica on another node
- [[data-modeling|Data Modeling]] — Interview methodology: three-factor schema driver, default-to-SQL framework, checklist
- [[relational-model|Relational Model]] — Table-based data model with tuples, attributes, and constraints
- [[relational-algebra|Relational Algebra]] — Fundamental query operations: select, project, union, join
- [[primary-key|Primary Key]] — Unique identifier for each row in a table
- [[foreign-key|Foreign Key]] — Reference to primary key in another table
- [[SQL]] — Declarative query language for relational databases
- [[document-database|Document Database]] — NoSQL stores JSON/BSON documents (MongoDB)
- [[vector-database|Vector Database]] — Stores embeddings for nearest-neighbor search
- [[group-by|GROUP BY]] — Partition rows into groups for aggregation
- [[HAVING]] — Filter groups after aggregation
- [[window-function|Window Function]] — Sliding calculations across related rows
- [[CTE]] — Common Table Expression: named temporary result set
- [[recursive-cte|Recursive CTE]] — Self-referencing CTE enabling recursion
- [[lateral-join|Lateral Join]] — Subquery referencing left table columns
- [[database-page|Database Page]] — Fixed-size block containing tuples or index data
- [[heap-file|Heap File]] — Unordered collection of pages
- [[storage-manager|Storage Manager]] — DBMS component managing disk I/O
- [[buffer-pool|Buffer Pool]] — Memory area caching disk pages
- [[disk-oriented-dbms|Disk-Oriented DBMS]] — Architecture assuming disk is primary storage
- [[frame-buffer-pool|Frame (Buffer Pool)]] — Fixed-size slot in buffer pool
- [[page-table|Page Table]] — Hash table tracking in-memory pages
- [[dirty-page|Dirty Page]] — Modified page not yet written to disk
- [[LRU]] — Least Recently Used cache eviction policy
- [[clock-replacement|Clock Replacement]] — Efficient LRU approximation
- [[slotted-page|Slotted Page]] — Page with slot array for variable-length tuples
- [[index-organized-table|Index-Organized Table]] — B+Tree with data in leaf nodes
- [[b-tree|B+Tree]] — Self-balancing tree index structure
- [[log-structured-storage|Log-Structured Storage]] — Append-only storage with compaction
- [[Tuple]] — Row data stored in pages
- [[row-store|Row Store]] — N-ary storage (row-oriented)
- [[column-store|Column Store]] — Decomposition storage (column-oriented)
- [[OLTP]] — Online transaction processing (row store workload)
- [[OLAP]] — Online analytical processing (column store workload)
- [[data-compression|Data Compression]] — Reducing storage size
- [[run-length-encoding|Run-Length Encoding]] — Compression for repeated values
- [[hash-table|Hash Table]] — Associative array using hash function
- [[hash-function|Hash Function]] — Maps keys to array indices
- [[linear-probe-hashing|Linear Probe Hashing]] — Static hash with collision probing
- [[chained-hashing|Chained Hashing]] — Bucket-linked list hash table
- [[extendible-hashing|Extendible Hashing]] — Dynamic hash with directory
- [[linear-hashing|Linear Hashing]] — Dynamic hash with split pointer
- [[clustered-index|Clustered Index]] — Table physically ordered by index key
- [[secondary-index|Secondary Index]] — Non-clustered index
- [[index-scan|Index Scan]] — Access method using index
- [[inverted-index|Inverted Index]] — For full-text search
- [[vector-index|Vector Index]] — For embeddings and nearest-neighbor search
- [[partial-index|Partial Index]] — Subset of table
- [[covering-index|Covering Index]] — Query satisfied from index only
- [[Latch]] — Short-duration lock for data structures
- [[reader-writer-latch|Reader-Writer Latch]] — Concurrent read/write lock
- [[latch-crabbing|Latch Crabbing]] — B+Tree concurrency protocol
- [[query-plan|Query Plan]] — Tree of operators for query execution
- [[iterator-model|Iterator Model]] — Pull-based query execution (Volcano)
- [[sequential-scan|Sequential Scan]] — Full table access
- [[nested-loop-join|Nested Loop Join]] — Simple nested iteration join
- [[sort-merge-join|Sort-Merge Join]] — Sort and merge approach
- [[hash-join|Hash Join]] — Hash-based matching
- [[Transformer]] — Attention-based deep learning architecture
- [[Self-Attention]] — Core transformer mechanism
- [[vision-transformer|Vision Transformer]] — Transformers for images
- [[self-supervised-learning|Self-Supervised Learning]] — Pretraining paradigm
- [[activation-function|Activation Function]] — ReLU, GELU, SwiGLU
- [[Normalization]] — BatchNorm, LayerNorm, RMSNorm
- [[skip-connection|Skip Connection]] — Residual connections
- [[multi-head-attention|Multi-Head Attention]] — Parallel attention heads
- [[positional-encoding|Positional Encoding]] — Position information in transformers
- [[BERT]] — Bidirectional encoder transformer

## Concepts (Scalability Architecture)

- [[load-balancing|Load Balancing]] — Distributing requests across multiple resources
- [[horizontal-scalability|Horizontal Scalability]] — Linear capacity increase with added machines
- [[Redundancy]] — Graceful degradation when components fail
- [[software-load-balancer|Software Load Balancer]] — Software-based load distribution (HAProxy)
- [[hardware-load-balancer|Hardware Load Balancer]] — Dedicated appliance for load balancing
- [[smart-client|Smart Client]] — Client-side load balancing logic
- [[Caching]] — Storing copies for faster access
- [[application-caching|Application Caching]] — Explicit caching in application code
- [[database-caching|Database Caching]] — Transparent database-level caching
- [[in-memory-cache|In-Memory Cache]] — RAM-based caching (Memcached, Redis)
- [[CDN]] — Content distribution network for static assets
- [[cache-invalidation|Cache Invalidation]] — Maintaining consistency between cache and source
- [[read-through-cache|Read-Through Cache]] — Cache that self-populates on miss
- [[write-through-cache|Write-Through Cache]] — Synchronous cache and database updates
- [[offline-processing|Offline Processing]] — Computation decoupled from user requests
- [[batch-processing|Batch Processing]] — Scheduled bulk data processing with collection, execution, and completion stages
- [[stream-processing|Stream Processing]] — Real-time event-driven data processing on continuous unbounded streams
- [[message-queue|Message Queue]] — Asynchronous communication channel
- [[scheduling-periodic-tasks|Scheduling Periodic Tasks]] — Cron-based recurring computation
- [[Map-Reduce]] — Batch processing model for large datasets
- [[platform-layer|Platform Layer]] — Intermediate API layer between apps and backend

## Concepts (Networking)

- [[IP Address]] — 32-bit (IPv4) / 128-bit (IPv6) network identifiers
- [[IPv4]] — Classic 32-bit addressing
- [[IPv6]] — Modern 128-bit successor
- [[CIDR Notation]] — /prefix subnet notation
- [[Subnet Mask]] — Binary mask separating network/host portions
- [[Broadcast Address]] — Send to all devices on a local subnet (all host bits = 1)
- [[Multicast Address]] — One-to-many group communication (Class D / ff00::/8)
- [[Static vs Dynamic IP]] — Manual configuration vs DHCP-assigned addresses
- [[SLAAC]] — IPv6 stateless address autoconfiguration without DHCP
- [[Private IP Address]] — RFC 1918 non-routable addresses
- [[Public IP Address]] — Globally routable addresses
- [[NAT]] — Network Address Translation
- [[algomaster-osi-model|OSI Model]] — 7-layer network communication framework
- [[OSI Layer 1 Physical|OSI Layer 1: Physical]] — Raw bit transmission over physical medium
- [[OSI Layer 2 Data Link|OSI Layer 2: Data Link]] — Frame organization, MAC addresses, switches
- [[OSI Layer 3 Network|OSI Layer 3: Network]] — Packet routing, IP addresses, routers
- [[OSI Layer 4 Transport|OSI Layer 4: Transport]] — Application delivery, ports, TCP/UDP
- [[OSI Layer 5 Session|OSI Layer 5: Session]] — Connection lifecycle management
- [[OSI Layer 6 Presentation|OSI Layer 6: Presentation]] — Translation, encryption, compression
- [[OSI Layer 7 Application|OSI Layer 7: Application]] — User-facing protocols (HTTP, DNS, FTP)
- [[Encapsulation and Decapsulation]] — How data flows through the stack
- [[OSI vs TCP IP Model|OSI vs TCP/IP Model]] — Theoretical vs deployed standards
- [[DNS]] — Domain name to IP resolution
- [[DNS Record]] — A, AAAA, CNAME, MX, TXT records
- [[Recursive Resolver]] — DNS query resolver
- [[Authoritative Name Server]] — Domain's official DNS server
- [[DNS Caching]] — DNS response caching
- [[Anycast]] — Global routing to nearest server (same IP, multiple locations)
- [[GeoDNS]] — Geographic DNS resolution for latency and compliance
- [[Proxy]] — Acts on behalf of clients
- [[Reverse Proxy]] — Acts on behalf of servers
- [[SSL Termination]] — SSL offloading at reverse proxy
- [[WAF]] — Web Application Firewall
- [[HTTP]] — HyperText Transfer Protocol
- [[HTTPS]] — HTTP over TLS
- [[TLS]] — Transport Layer Security
- [[HTTP 2|HTTP/2]] — HTTP version 2 (multiplexing)
- [[HTTP 3|HTTP/3]] — HTTP version 3 (QUIC/UDP)
- [[TCP]] — Connection-oriented, reliable
- [[UDP]] — Connectionless, fast
- [[Round Robin]] — Sequential distribution
- [[Weighted Round Robin]] — Capacity-based distribution
- [[Least Connections]] — Fewest active connections
- [[Least Response Time]] — Fastest response time routing
- [[IP Hash]] — Client IP hash for sticky sessions
- [[Health Check]] — Server health monitoring
- [[Checksums]] — Error detection fingerprints
- [[CRC]] — Cyclic Redundancy Check
- [[Parity Bit]] — Single-bit odd/even error detection
- [[MD5]] — 128-bit hash (deprecated)
- [[SHA-256]] — 256-bit current standard
- [[Cryptographic Hash]] — One-way security function
- [[algomaster-api|API]] — Application Programming Interface
- [[REST API]] — Representational State Transfer
- [[GraphQL]] — Query language for APIs
- [[gRPC]] — High-performance RPC
- [[API Gateway]] — Central API management
- [[Rate Limiting]] — Request throttling per client
- [[distributed-rate-limiter|Distributed Rate Limiter]] — Global rate-limit enforcement across gateways using shared state
- [[rate-limit-rule|Rate Limit Rule]] — Policy object defining client scope, endpoint scope, quota, and priority
- [[token-bucket|Token Bucket]] — Token-based rate limiting that allows bursts
- [[leaky-bucket|Leaky Bucket]] — Queue-based rate limiting that smooths traffic
- [[fixed-window-counter|Fixed Window Counter]] — Time-windowed counter with boundary problem
- [[sliding-window-log|Sliding Window Log]] — Timestamp log; accurate but memory-intensive
- [[sliding-window-counter|Sliding Window Counter]] — Hybrid: weighted sum of current + previous window
- [[rate-limiter-failure-mode|Rate Limiter Failure Mode]] — Fail-open vs fail-closed behavior when limiter state is unavailable
- [[rate-limiter-hot-key|Rate Limiter Hot Key]] — One client identifier overloading a rate-limit shard
- [[dynamic-rate-limit-configuration|Dynamic Rate Limit Configuration]] — Runtime updates to rate-limit rules via polling or push
- [[DDoS Protection]] — Edge filtering and mitigation for malicious distributed traffic
- [[wiki/concepts/rest-api-design-best-practices|REST API Design Best Practices]] — Resource-oriented URIs, proper HTTP usage, predictable errors
- [[http-202|HTTP 202 Accepted]] — Request accepted for async processing (not yet complete)
- [[error-response-format|Error Response Format]] — Standardized JSON error structure with field-level details
- [[uri-naming-conventions|URI Naming Conventions]] — Plural nouns, no verbs, no nesting, trailing slash handling
- [[query-string-filtering|Query String Filtering]] — Filter resource collections via URL query parameters
- [[page-pagination|Page Pagination]] — Numbered pages with page + page_size parameters
- [[cursor-based-pagination|Cursor-Based Pagination]] — Opaque pointer-based pagination, stable under real-time writes
- [[api-versioning|API Versioning]] — URL vs. header strategies for evolving an API contract
- [[authentication-vs-authorization|Authentication vs. Authorization]] — Verifying identity vs. verifying permission
- [[api-key|API Key]] — Application/service credential for server-to-server and developer access
- [[JWT]] — Self-contained signed token carrying identity claims
- [[RBAC]] — Role-based permission assignment for authorization
- [[Over-fetching]] — Returns more data than needed (REST issue)
- [[Under-fetching]] — Multiple requests for related data (REST issue)
- [[WebSockets]] — Full-duplex bidirectional communication over persistent TCP connection
- [[http-101|HTTP 101]] — Switching Protocols status code for WebSocket handshake
- [[Polling]] — Client repeatedly requests server at fixed intervals
- [[Long-Polling]] — Server holds response until data available
- [[frame-websocket|Frame (WebSocket)]] — Minimal-overhead data unit in WebSocket protocol
- [[Webhooks]] — Event-driven push notifications via HTTP POST
- [[event-idempotency|Event Idempotency]] — Exactly-once processing via event ID deduplication
- [[web-caching|Web Caching]] — Server-side and client-side caching of web artifacts
- [[session-management|Session Management]] — Centralized HTTP session store for elastic architectures
- [[Cache-Aside]] — Lazy loading pattern: app checks cache, loads from DB on miss (Memcached pattern)
- [[write-behind-cache|Write-Behind Cache]] — Async write-back pattern: app writes to cache, async flush to DB
- [[refresh-ahead-cache|Refresh-Ahead Cache]] — Proactive refresh of hot entries before TTL expiry
- [[http-caching|HTTP Caching]] — Protocol-level caching across browsers, proxies, and CDNs (RFC 7234)
- [[browser-caching|Browser Caching]] — Client-side filesystem HTTP cache, heuristics, multi-layer complexity
- [[proxy-cache|Proxy Cache]] — Private HTTP reverse proxy caches (Varnish, Squid, Nginx, Traffic Server)
- [[Cache-Control]] — HTTP caching directives: max-age, no-store, no-cache, must-revalidate, public, private, s-maxage
- [[vary-header|Vary Header]] — Content negotiation cache key extension, normalization, combinatorial explosion
- [[conditional-request|Conditional Request]] — ETag/If-Modified-Since validation, 304 Not Modified flow
- [[ETag]] — Entity Tags for resource version validation (strong vs weak)
- [[write-around-cache|Write-Around Cache]] — Bypass cache on writes, cache only reads
- [[tag-based-invalidation|Tag-Based Invalidation]] — Bulk cache invalidation by grouping entries under tags
- [[version-based-invalidation|Version-Based Invalidation]] — Version counters for cache freshness without explicit purge
- [[cache-warming|Cache Warming]] — Pre-populating cache before expected load
- [[cache-stampede|Cache Stampede]] — Thundering herd problem when multiple requests miss cache simultaneously
- [[cache-hot-key|Cache Hot Key]] — Single cache key overwhelming one node; replication/local-fallback/rate-limit mitigations
- [[in-process-caching|In-Process Caching]] — Local memory inside an application process, unshared across instances
- [[edge-cache|Edge Cache]] — Geographically distributed cache layer for low-latency content delivery
- [[dns-negative-caching|DNS Negative Caching]] — Caching DNS nonexistence (NXDOMAIN/NODATA), RFC 2308
- [[acid-transactions|ACID Transactions]] — Atomicity, Consistency, Isolation, Durability: database transaction guarantees
- [[NoSQL]] — Non-relational databases: key-value, document, column-family, graph; horizontal scaling, BASE
- [[dead-letter-queue|Dead Letter Queue]] — Holding queue for permanently failing events
- [[exponential-backoff|Exponential Backoff]] — Retry strategy with increasing delays and jitter
- [[Idempotency]] — Same operation multiple times = same result; critical for distributed systems
- [[idempotency-key|Idempotency Key]] — Unique client-generated ID to prevent duplicate processing
- [[deduplication-store|Deduplication Store]] — Storage for tracking processed operation identifiers
- [[Upsert]] — Update-or-insert database operation for idempotent writes

## Concepts (OOP/LLD)

### Building Blocks

- [[Class]] — Blueprint/template defining object structure and behavior
- [[Object]] — Concrete instance of a class with actual values
- [[Interface]] — Contract defining required methods without implementation

### Four Pillars

- [[Encapsulation]] — Bundling data with methods, restricting direct access
- [[Abstraction]] — Hiding complexity, exposing essential features
- [[Inheritance]] — Deriving child classes from parent classes
- [[Polymorphism]] — Objects of different types through common interface

### Object Relationships

- [[Association]] — "Knows-about" relationship, both independent
- [[Aggregation]] — "Has-a" with independent parts
- [[Composition]] — "Has-a" with owned parts that die with whole
- [[Dependency]] — Temporary "uses-a" relationship
- [[Realization]] — Interface to implementing class relationship
- [[Enum]] — Fixed set of named constants with type safety
- [[type-safety|Type Safety]] — Compiler prevents operations on inappropriate types
- [[state-machine|State Machine]] — System in finite states with transitions
- [[interface-segregation|Interface Segregation Principle]] — Clients not forced to depend on unused methods
- [[dependency-inversion|Dependency Inversion Principle]] — High-level and low-level depend on abstractions
- [[dependency-injection|Dependency Injection]] — Dependencies passed in from external sources
- [[solid-principles|SOLID Principles]] — Five OOP design principles (SRP, OCP, LSP, ISP, DIP)
- [[access-modifiers|Access Modifiers]] — private, protected, public visibility control
- [[getter-setter|Getter and Setter Pattern]] — Controlled access via getX()/setX()
- [[data-validation|Data Validation]] — Checking constraints before accepting data
- [[abstract-class|Abstract Class]] — Blueprint with abstract + concrete methods

### Design Principles

- [[dry-principle|DRY Principle]] — Don't repeat yourself, single source of truth
- [[yagni-principle|YAGNI Principle]] — Don't build for requirements that don't exist yet
- [[kiss-principle|KISS Principle]] — Keep it simple, avoid over-engineering
- [[public-api|Public API]] — External interface hiding internal complexity
- [[method-overriding|Method Overriding]] — Subclass provides specific implementation of parent method
- [[method-overloading|Method Overloading]] — Multiple methods with same name, different parameters

## Architecture Patterns

- [[client-server-architecture|Client-Server Architecture]] — Foundational computing model with clients, servers, and networks
- [[peer-to-peer-network|Peer-to-Peer Network]] — Decentralized architecture where peers act as both clients and servers
- [[stateful-architecture|Stateful Architecture]] — Server retains client data across requests (sessions, carts, auth)
- [[stateless-architecture|Stateless Architecture]] — Each request independent; server discards all temporary data after responding

## Design Principles & Trade-Offs

- [[system-design-trade-offs|System Design Trade-Offs]] — The meta-framework of 15 fundamental system design trade-offs
- [[one-tier-architecture|One-Tier Architecture]] — Monolithic single-application model (UI + logic + data together)
- [[two-tier-architecture|Two-Tier Architecture]] — Client (UI) + server (logic + data) split
- [[three-tier-architecture|Three-Tier Architecture]] — Presentation + application + data layers
- [[ntier-architecture|N-Tier Architecture]] — 3-tier plus specialized layers (caching, auth, LB, etc.)
- [[Microservices]] — Loosely coupled, independently deployable services per bounded context
- [[serverless-architecture|Serverless Architecture]] — Cloud-managed event-driven functions, pay-per-use, auto-scaling
- [[FaaS]] — Functions as a Service, the execution model behind serverless

## Harness Engineering (AI Agents)

- [[harness-engineering|Harness Engineering]] — Everything outside model weights: instruction/tool/environment/state/feedback subsystems
- [[capability-gap|Capability Gap]] — Benchmark pass rate vs. real-world task success
- [[harness-induced-failure|Harness-Induced Failure]] — Capable model fails because the surrounding system prevents reliable execution
- [[verification-gap|Verification Gap]] — Distance between agent confidence and actual correctness
- [[diagnostic-loop|Diagnostic Loop]] — Execute, observe, attribute to a layer, fix, rerun
- [[definition-of-done|Definition of Done]] — Explicit, command-checkable completion criteria
- [[context-anxiety|Context Anxiety]] — Rushed, verification-skipping behavior under low remaining context
- [[agent-state-management|Agent State Management]] — Preserving progress and decisions across sessions
- [[controlled-variable-exclusion-test|Controlled Variable Exclusion Test]] — Ablate one harness subsystem at a time to measure its marginal contribution
- [[knowledge-visibility-gap|Knowledge Visibility Gap]] — Project knowledge that lives only in people's heads, invisible to the agent
- [[system-of-record|System of Record]] — The repo as authoritative source, not just code storage
- [[fresh-session-test|Fresh Session Test]] — Diagnostic: can a brand-new agent session answer baseline questions from repo contents alone?
- [[agent-state-acid-principles|Agent State ACID Principles]] — Atomicity/consistency/isolation/durability applied to agent progress tracking
- [[instruction-bloat|Instruction Bloat]] — Instruction file occupying 10-15% of the context window, crowding out task reasoning
- [[lost-in-the-middle|Lost in the Middle]] — LLMs use mid-document information worse than start/end (Liu et al. 2023)
- [[instruction-signal-to-noise-ratio|Instruction Signal-to-Noise Ratio]] — Proportion of a file's instructions actually relevant to the current task
- [[entry-file|Entry File]] — Short router document (50-200 lines) pointing to topic docs, not containing all detail itself
- [[rebuild-cost|Rebuild Cost]] — Time for a new agent session to reach executable, oriented state
- [[Drift]] — Growing gap between agent's believed repo state and actual repo state
- [[compaction-vs-reset|Compaction vs. Reset]] — Within-session summarization vs. fresh session from persisted artifacts
- [[decision-log|Decision Log]] — DECISIONS.md capturing why a choice was made, not just what was built
- [[harness-initialization-flow|Harness Initialization Flow]] — Explicit clock-in/clock-out routines bookending an agent session
- [[initialization-phase|Initialization Phase]] — Dedicated one-time project setup phase separated from implementation work
- [[startup-readiness-checklist|Startup Readiness Checklist]] — Document verifying, not just claiming, that setup steps completed successfully
- [[overreach-and-under-finish|Overreach and Under-finish]] — Activating too many tasks at once, cyclically producing low completion ratios
- [[wip-limit|WIP Limit]] — Kanban-derived cap on simultaneous tasks; WIP=1 is the safe default for agents
- [[completion-evidence|Completion Evidence]] — Executable per-task verification, plus the Verified Completion Rate (VCR) metric
- [[scope-surface|Scope Surface]] — Externalized DAG of task states so a fresh session sees what's done/blocked
- [[harness-primitive|Harness Primitive]] — Machine-enforced artifact other harness components depend on, not just a human-readable document
- [[premature-completion-declaration|Premature Completion Declaration]] — Agent asserts done based on local code confidence, not global system verification
- [[confidence-calibration-bias|Confidence Calibration Bias]] — Systematic overconfidence gap (Guo et al. 2017), sharper still for self-evaluation
- [[worker-checker-separation|Worker/Checker Separation]] — Independent critical evaluator agent instead of self-evaluation
- [[three-layer-termination-validation|Three-Layer Termination Validation]] — Syntax/static -> runtime behavior -> system-level confirmation, no layer skippable
- [[verification-validation-dual-gate|Verification-Validation Dual Gate]] — Spec-correctness gate plus end-to-end-requirements gate, both must pass
- [[completion-priority-constraint|Completion Priority Constraint]] — Functional correctness first, then performance, then style; no refactoring until verified
- [[architectural-boundary-enforcement-rules|Architectural Boundary Enforcement Rules]] — Architecture docs converted into executable checks (e.g. a build-failing grep pattern)
- [[review-feedback-promotion|Review Feedback Promotion]] — Recurring code-review comments converted into permanent automated checks
- [[layered-domain-architecture|Layered Domain Architecture]] — OpenAI's fixed-layer pattern (Types->Config->Repo->Service->Runtime->UI), forward dependencies only
- [[layered-observability|Layered Observability]] — Runtime layer (what happened) plus process layer (why it counts as accepted), designed together
- [[task-trace|Task Trace]] — Complete decision-path record per task, OpenTelemetry-style, analogous to distributed request tracing
- [[sprint-contract|Sprint Contract]] — Pre-coding agreement on scope, verification standards, and exclusions, negotiated before work starts
- [[evaluator-rubric|Evaluator Rubric]] — Quantifiable scoring dimensions with explicit thresholds, making evaluation reproducible
- [[quality-document|Quality Document]] — Living per-module A/B/C rating across verification, understandability, test stability, compliance
- [[cleanup-loop|Cleanup Loop]] — Dual-mode maintenance (immediate + periodic), idempotent operations, reversing default entropy growth
- [[harness-simplification|Harness Simplification]] — Periodically removing harness constraints as model capability improves, not just adding more

## Problems

- [[wiki/problems/index|Problems Index]] — master table of solved LeetCode/interview problems, pattern + optimal approach per entry

## Queries

- [[HALP|How does YouTube HALP work?]] — HALP: hybrid ML + heuristic cache eviction for YouTube CDN
