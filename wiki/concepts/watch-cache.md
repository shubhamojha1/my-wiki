---
title: "Watch Cache"
type: concept
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md"]
---

# Watch Cache

A watch cache lets [[kube-apiserver]] share an upstream change stream among many clients. It keeps current objects for reads and recent events for watchers resuming after a gap. Each server replica maintains its own in-memory view.

## Why keep recent events?

Suppose the initial list at revision 120 contains A and B. At 121, B disappears. A new client can read the current set containing A. A reconnecting client with both objects needs the deletion event to remove B. If history expires, HTTP 410 tells the client to replace its local view using the [[list-watch-pattern|List-Watch Pattern]].

## A consistent read from memory

1. Establish a current revision with [[etcd]], say 125.
2. If the cache has only processed through 123, wait for progress through 125.
3. For a supported request, serve the view from memory. Individual objects can still have older modification revisions.

Progress notifications allow a quiet resource stream to advance. A client bookmark likewise advances the consumer's checkpoint without changing an object. See [[resource-version|Resource Version]].

With 500 watchers each receiving 100 events per second, the API server still delivers 50,000 events per second. Sharing the upstream watch reduces the repeated work at storage.

[[kubernetes-apiserver-architecture|Architecture source]]
