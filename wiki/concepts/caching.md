---
title: "Caching"
type: concept
tags: [performance, architecture, optimization]
created: 2026-04-23
sources: ["lethain.com/introduction-to-architecting-systems-for-scale/", "https://aws.amazon.com/caching/", "https://github.com/donnemartin/system-design-primer#cache", "https://www.freecodecamp.org/news/http-caching-in-depth-part-1-a853c6af99db/", "https://www.freecodecamp.org/news/an-in-depth-introduction-to-http-caching-cache-control-and-vary/"]
---

# Caching

**Definition:** Storing copies of data or precomputed results in faster storage to reduce access latency and backend load.

## What Caching Solves

Caching enables:
1. **Better resource utilization** — More work from existing hardware
2. **Reduced latency** — Faster response times for cached data
3. **New product requirements** — Makes previously unattainable features feasible

## Three Caching Strategies

### 1. Precalculate Results
Compute expensive results in advance (e.g., daily analytics summaries)

### 2. Pre-generate Indexes
Create optimized access structures (e.g., "suggested users" based on click history)

### 3. Cache Frequently Accessed Data
Store copies in a faster backend (e.g., Memcached instead of PostgreSQL)

## Timing Considerations

Caching is important **earlier** in development than load balancing. Starting with a consistent caching strategy:
- Saves time later
- Ensures access patterns work with caching mechanisms
- Avoids optimizing patterns that become irrelevant with caching

## Caching Layers

```
[User Request]
    ↓
[CDN Cache] (static assets)
    ↓
[Application Cache] (computed data)
    ↓
[Database Cache] (query results)
    ↓
[Database] (source of truth)
```

## Cache Types by Location

| Location | Examples | Scope |
|----------|----------|-------|
| Client | Browser cache | Per-user |
| CDN | CloudFront, Fastly | Global |
| Application | Memcached, Redis | Shared |
| Database | Query cache | Per-DB |

Two further location distinctions worth naming explicitly: [[in-process-caching|In-Process Caching]] (local memory inside a single application process — fastest possible, but not shared across instances, best for small values like config/feature flags) is a different axis from **client-side caching** (data cached on the user's device or within a client library — [[browser-caching|Browser Caching]] documents the HTTP-protocol-level version of this; the backend has limited control over it either way).

## Challenges

- **Consistency** — Cache may drift from source of truth
- **Cold starts** — Cache misses after restart
- **Hot spots** — Popular items may overwhelm single cache server; see [[cache-hot-key|Cache Hot Key]] for mitigations (replication, local fallback cache, rate limiting)
- **Invalidation** — Knowing when to evict stale data

## Interview Approach

When caching comes up in a system design interview, introduce it only after identifying a specific bottleneck with concrete metrics (e.g. "this query runs at 500ms and gets hit 10k times/sec"), then walk through in order: what to cache, which architecture ([[Cache-Aside]] vs. [[write-through-cache|write-through]] vs. [[write-behind-cache|write-behind]]), which eviction policy, and what downsides the choice introduces. Caching always trades some staleness/complexity for reduced latency and backend load — naming that tradeoff explicitly is part of the answer, not an afterthought.

## Four Cache Update Strategies

| Strategy | Write Path | Read Path | Consistency | Use Case |
|----------|-----------|-----------|-------------|----------|
| [[Cache-Aside]] (lazy loading) | App writes to DB | Cache miss → load from DB → populate cache | Eventual | Read-heavy, Memcached pattern |
| [[write-through-cache\|Write-Through]] | Write cache + DB synchronously | Cache hit | Strong | Consistency-critical |
| [[write-behind-cache\|Write-Behind]] | Write cache only, async flush to DB | Cache hit | Weak (async) | Write-heavy, non-critical data |
| [[refresh-ahead-cache\|Refresh-Ahead]] | Configurable | Cache auto-refreshes before TTL expiry | Strong (if prediction accurate) | Predictable access patterns |

### Cache-Aside (Lazy Loading)

Most common pattern. App checks cache; on miss, loads from DB, populates cache, returns. Used by [[Memcached]]. Simple but has 3-trip penalty on misses and risk of stale data.

### Write-Through

Cache is main data store; synchronously writes to DB. Never stale, but write latency is higher.

### Write-Behind (Write-Back)

App updates cache; DB write happens asynchronously in background. Fast writes; risk of data loss on cache failure.

### Refresh-Ahead

Cache proactively refreshes hot entries nearing TTL expiration. Low latency if predictions are accurate; wastes resources if not.

## HTTP Caching (Protocol Level)

HTTP caching operates at three tiers:
- **[[browser-caching|Browser Caching]]** — client-side filesystem cache, instant delivery, no server-invoked invalidation
- **[[proxy-cache|Proxy Cache]]** — private reverse proxies (Varnish, Nginx, Squid) between client and origin
- **[[CDN]]** — globally distributed proxy servers ([[amazon-cloudfront|Amazon CloudFront]], Akamai, Fastly)

All three speak the same HTTP protocol (RFC 7234) and can be modeled as a single logical proxy.

### Why HTTP Caching Matters

Latency, not bandwidth, is the bottleneck. A typical web app requires ~75 requests × ~8 round trips each = ~600 RT. At 50ms RTT (Europe↔US), that's ~30 seconds of pure latency. HTTP caching reduces this by serving from browser disk or CDN edge — effectively reducing the network distance to zero on cache hits. See [[http-caching|HTTP Caching]] for details.

## AWS 5-Layer Caching Stack

| Layer | Use Case | AWS Solution |
|-------|----------|-------------|
| Client-Side | Accelerate web content from browser | HTTP Cache Headers |
| DNS | Domain to IP resolution | [[amazon-route-53\|Amazon Route 53]] |
| Web | Static asset delivery, session management | [[amazon-cloudfront\|Amazon CloudFront]], [[amazon-elasticache\|ElastiCache]] |
| App | Application performance, data access | [[amazon-elasticache\|ElastiCache]] (Redis, Memcached) |
| Database | Reduce DB query latency | [[amazon-elasticache\|ElastiCache]] (Redis, Memcached) |

## AWS Distributed Caching Pattern

A dedicated caching layer with independent lifecycle allows app nodes to scale in/out without affecting the cache. Centralized caches benefit all consumers (vs local caches scoped to a single node). [[amazon-elasticache|Amazon ElastiCache]] implements this pattern with managed Redis and Memcached.

## Benefits (per AWS)

1. **Improve Application Performance** — sub-millisecond reads from RAM
2. **Reduce Database Cost** — single cache replaces multiple DB instances
3. **Predictable Performance** — mitigates usage spikes (Super Bowl, Black Friday)
4. **Eliminate Hotspots** — cache popular keys (celebrity profiles, trending products)
5. **Increase Read Throughput** — hundreds of thousands of IOPS per instance

## Related Concepts

[[application-caching|Application Caching]], [[database-caching|Database Caching]], [[in-memory-cache|In-Memory Cache]], [[in-process-caching|In-Process Caching]], [[CDN]], [[http-caching|HTTP Caching]], [[browser-caching|Browser Caching]], [[proxy-cache|Proxy Cache]], [[Cache-Control]], [[vary-header|Vary Header]], [[conditional-request|Conditional Request]], [[ETag]], [[cache-invalidation|Cache Invalidation]], [[read-through-cache|Read-Through Cache]], [[write-through-cache|Write-Through Cache]], [[write-behind-cache|Write-Behind Cache]], [[Cache-Aside]], [[refresh-ahead-cache|Refresh-Ahead Cache]], [[LRU]], [[cache-hot-key|Cache Hot Key]], [[web-caching|Web Caching]], [[session-management|Session Management]], [[amazon-elasticache|Amazon ElastiCache]], [[amazon-cloudfront|Amazon CloudFront]], [[amazon-route-53|Amazon Route 53]]