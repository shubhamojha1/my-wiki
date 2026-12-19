---
title: "Kubernetes API Concepts"
type: blog
tags: [blog, api, rest, distributed-systems, pagination]
created: 2026-12-19
author: "Kubernetes"
url: "https://kubernetes.io/docs/reference/using-api/api-concepts/"
status: read
rating:
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/"]
---

## One-line take

A controller can build a local view in pages, follow changes from one precise point, and still check for competing writes before it acts.

## Summary

### Addressing an object

Consider a dashboard that lists Pods in the `shop` namespace and lets an operator change a label. A **resource** is the API endpoint it uses, a **kind** describes the shape of the returned data, and an **object** is one instance. A name identifies an object within its resource and scope. Recreating the same name gives the replacement a new UID.

| Request | Meaning |
|---|---|
| `GET /api/v1/namespaces/shop/pods` | List the namespace’s Pods as a PodList |
| `GET /api/v1/pods` | List Pods across namespaces |
| `GET /api/v1/namespaces/shop/pods/cart` | Read one Pod |
| `GET /apis/apps/v1/namespaces/shop/deployments/cart/status` | Read a subresource through a named API group |

The core group uses `/api/v1`. Other groups use `/apis/{group}/{version}`. Cluster-scoped resources omit the namespace segment. POST creates at a collection, PUT replaces at a name, PATCH edits, and DELETE requests removal. Kubernetes distinguishes get, list and watch for authorization even though all three use HTTP GET. A multi-object manifest can partly succeed because the client submits separate writes.

### Building the dashboard

1. Request `GET /api/v1/namespaces/shop/pods?limit=500`. Save the **collection’s** `metadata.resourceVersion`. Suppose it is `120` and the Pod named cart was last changed at `93`.
2. Pass each opaque `metadata.continue` value back as the URL-encoded `continue` parameter, keeping the same query. Stop when the token is empty. A short page can still have a successor. Selectors can make `remainingItemCount` unavailable.
3. Suppose cart changes at `121` while page two loads. All pages describe the snapshot at `120`. Start `GET /api/v1/namespaces/shop/pods?watch=true&resourceVersion=120` with the same filters. The change at `121` arrives on the stream, even though it happened before the watch opened.
4. Insert or replace entries on ADDED and MODIFIED, remove them on DELETED. Save progress after applying each event. With `allowWatchBookmarks=true`, a BOOKMARK can advance that checkpoint without changing any Pod. Its arrival has no fixed schedule.

This combines [[consistent-snapshot-pagination|Consistent Snapshot Pagination]] and the [[list-watch-pattern|List-Watch Pattern]]. The token moves through one snapshot. The version moves the client forward in time.

### Choosing freshness and recovering from failures

| Version supplied | GET | Ordinary LIST without paging | WATCH |
|---|---|---|---|
| Omitted | Most recent | Most recent | Start with current state and follow changes |
| `0` | Any available state | Any available state | Start from available state, possibly stale |
| Known nonzero value | At least that fresh | At least that fresh by default | Deliver changes after that checkpoint |

For a list, `resourceVersionMatch=NotOlderThan` permits a newer collection. `Exact` requests the specified snapshot. With a limit and a nonzero version, the first page defaults to exact matching. Subsequent pages use the token. See [[resource-version|Resource Version]] for object versus collection semantics.

| What went wrong | What the client should do |
|---|---|
| Stream disconnected | Reopen from the last processed checkpoint |
| Watch returned 410 Gone | History has expired. Rebuild the cache from a fresh list and resume there |
| Page token expired with 410 Gone | Restart at page one if the result must be consistent. A replacement token can mix snapshots |
| Requested version is ahead of the server | Allow for a wait or timeout. Honor retry guidance and reconsider the requested version |
| Server returned 429 during cache startup | Respect `Retry-After` and use [[exponential-backoff\|Exponential Backoff]] |

A new list restores the present state. An object created and deleted entirely during the gap can disappear from the record. This matters if the application needs an audit trail.

### Reducing memory and traffic

A streaming list uses `watch=true&sendInitialEvents=true&resourceVersionMatch=NotOlderThan&allowWatchBookmarks=true`. Existing Pods arrive as synthetic ADDED events. The initial bookmark marks completion, then live events continue. Counting those first events as new launches would inflate a launch metric.

On servers supporting sharded watches, replicas can select disjoint hash ranges with `shardSelector` on both requests. Check the list’s `metadata.shardInfo` before assuming the split worked. A server that ignores the selector can send every replica the full collection.

JSON is the default. Clients can negotiate YAML, Kubernetes Protobuf or, when enabled, CBOR. Offer JSON as a fallback when requesting Protobuf because custom resources may lack support. Gzip reduces transfer size. Incremental encoding reduces server buffering within a response, while pagination bounds each request.

A terminal can request a Table with server-selected columns. A names-only dashboard can request PartialObjectMetadata and omit spec and status. Use an `Accept` fallback if a full object is acceptable when a server cannot serve the requested representation. Otherwise expect 406. A typed PodList is distinct from the generic List wrapper a command-line tool may print.

### Changing the label safely

The dashboard read cart at `93`. If it sends a full replacement after the change at `121`, the stale object version triggers 409 Conflict. Fetch cart again, check whether the label change still makes sense, and recompute it. This is [[optimistic-concurrency-control|Optimistic Concurrency Control]].

| Mechanism | When to choose it | Failure to anticipate |
|---|---|---|
| PUT | Replace a complete representation | An older client can omit fields it does not understand |
| JSON Patch | Test a value and perform ordered edits | Array indices can shift. Test assumptions first |
| JSON Merge Patch | Change a few nested properties | Arrays are replaced as a unit and null removes a property |
| Strategic Merge Patch | Merge supported built-in lists by schema keys | Unavailable for CRD-defined resources |
| [[server-side-apply\|Server-Side Apply]] | Declare fields a manager intends to maintain | A different manager may own a conflicting value |

### Previewing writes and observing deletion

The server checks field types. For unknown or duplicate fields, `fieldValidation` selects Ignore, Warn or Strict. Strict rejects the request. A dry run with `dryRun=All` exercises authorization, admission, defaulting and validation without persistence. A webhook with unsafe side effects can prevent the preview. Generated names, timestamps or identifiers can change on the real request.

A successful delete can leave cart visible with a deletion timestamp. Controllers finish cleanup and remove their finalizers independently. Depending on finalizer order can deadlock cleanup. Once the grace period and finalizer conditions permit, storage removal can finish. The exceptional recovery path for unreadable stored objects bypasses safeguards and can strand dependents.

### What the server cache changes

The API server’s watch cache can serve consistent reads after confirming it has caught up to the required storage revision. It can also supply current state for write retries on supported servers. The dashboard still needs its own checkpoint and conflict handling. Streaming lists, sharding, encodings and cache behavior vary by server version and enabled features.

## Key ideas

- Which Pod did I edit? Check its UID and object version.
- Did I finish loading the snapshot? Check the continuation token.
- Where do I start watching? Use the collection version, even for an empty list.
- Can I retry a conflict? First distinguish stale state from disagreement over field ownership.

## My take

## Q&A

[[kubernetes-api-concepts-explained|Full explanation with diagrams, examples and system design interview notes]]

**Q. How do the key Kubernetes API concepts fit together?**

**A.** Imagine a dashboard showing the Pods for a shopping service. Its first list shows A, B and C at collection version 120. The dashboard receives A and B on page one. Someone deletes C before page two arrives. Page two still includes C because the continuation token belongs to the original snapshot. A watch starting from 120 then reports the deletion. The dashboard ends up showing A and B, even though the deletion happened before the watch connected.

The continuation token answers “Which page comes next?” The collection version answers “Which changes do I still need?” If the server has discarded the history, a new list restores current state but cannot reconstruct every event.

Writes raise a separate question. If a user edits A, its individual version lets the server reject a stale replacement. If two tools declare different values for the same managed field, they must resolve who should control it. Rereading the object alone cannot settle that disagreement.

## Related

- Author and project — [[Kubernetes]]
- [[REST API]] and [[rest-api-design-best-practices|REST API Design Best Practices]] cover the HTTP conventions behind resource paths and updates.
- [[service-discovery|Service Discovery]] gives a use case for keeping a changing endpoint set locally.
- [Original Kubernetes reference](https://kubernetes.io/docs/reference/using-api/api-concepts/)
