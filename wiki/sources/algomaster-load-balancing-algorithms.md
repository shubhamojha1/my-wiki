---
title: "Load Balancing Algorithms"
type: source
tags: [system-design, networking, load-balancing]
created: 2026-04-28
sources: ["algomaster-load-balancing-algorithms"]
---

# Load Balancing Algorithms

**Load balancing** distributes incoming traffic across multiple servers to prevent overload and improve performance/availability.

## Algorithms

### Round Robin
- Requests sequentially to each server
- Simple, even distribution
- Use when servers have similar capacity
- [Python code](https://github.com/ashishps1/awesome-system-design-resources/blob/main/implementations/python/load_balancing_algorithms/round_robin.py.py)

### Weighted Round Robin
- Servers assigned weights based on capacity
- Higher weight = more requests
- Example: weights `[5, 1, 1]` → server1 gets 5x traffic
- [Python code](https://github.com/ashishps1/awesome-system-design-resources/blob/main/implementations/python/load_balancing_algorithms/weighted_round_robin.py)

### Least Connections
- Routes to server with fewest active connections
- Dynamic, adapts to current load
- Requires `release_connection()` when request completes
- [Python code](https://github.com/ashishps1/awesome-system-design-resources/blob/main/implementations/python/load_balancing_algorithms/least_connections.py)

### Least Response Time
- Routes to server with fastest response time
- Minimizes latency; adapts to performance changes
- [Python code](https://github.com/ashishps1/awesome-system-design-resources/blob/main/implementations/python/load_balancing_algorithms/least_response_time.py)

### IP Hash
- Hash of client IP to determine server
- Enables sticky sessions (same client → same server)
- Uses MD5 hash modulo server count
- [Python code](https://github.com/ashishps1/awesome-system-design-resources/blob/main/implementations/python/load_balancing_algorithms/ip_hash.py)

## Health Checks

### Active Health Checks
- Periodic probes (HTTP GET /health)
- Parameters: interval, timeout, healthy/unhealthy thresholds

### Passive Health Checks
- Observe actual traffic
- Detect failures from request patterns

## Layer 4 vs Layer 7

| Feature | L4 (Transport) | L7 (Application) |
|---------|---------------|-----------------|
| OSI Layer | 4 (TCP/UDP) | 7 (HTTP/HTTPS) |
| Inspects | IP, port | URLs, headers, cookies |
| Latency | Very low | 1-5ms overhead |
| SSL Termination | No | Yes |

## Related Concepts

- [[load-balancing|Load Balancing]] — Parent concept
- [[Health Check]] — Server health monitoring
- [[Sticky Session]] — Session persistence

## Source

- AlgoMaster: [Load Balancing Algorithms](https://blog.algomaster.io/p/load-balancing-algorithms-explained-with-code) (June 2024)