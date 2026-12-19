---
title: "How does the Kubernetes API keep clients in sync and prevent conflicting writes?"
type: query
tags: [api, rest, distributed-systems, pagination]
created: 2026-12-19
sources: ["https://kubernetes.io/docs/reference/using-api/api-concepts/"]
---

# Kubernetes API concepts explained

[[kubernetes-api-concepts|Reference notes]] · [Original documentation](https://kubernetes.io/docs/reference/using-api/api-concepts/)

Imagine you're building a distributed system where hundreds of independent programs continuously read and modify the same data. You need to solve five problems.

- How do programs access resources consistently?
- How do they discover changes without constantly polling?
- How do they retrieve millions of records efficiently?
- How do they avoid overwriting each other's changes?
- How do they recover when connections fail?

The central idea in [[Kubernetes]] is that each client can **read a snapshot, follow changes from that point, and check its assumptions before writing**. Let's build a dashboard for a payment service to see how that works.

## 1. Everything is represented as an object

Kubernetes exposes cluster resources through a [[REST API]]. A **resource** is what you address through the API, a **kind** describes the shape of the data, and an **object** is one instance. Pods, Deployments, Services and ConfigMaps are all examples of kinds.

A Pod runs one or more containers together. A Deployment describes how a set of Pods should be managed. Here's a shortened Deployment as our dashboard might read it.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-service
  namespace: production
  resourceVersion: "120"
spec:
  replicas: 3
status:
  readyReplicas: 2
```

| Field | Meaning |
|---|---|
| `apiVersion` | API group and version used to represent the object |
| `kind` | Type of object |
| `metadata` | Identity, scope and bookkeeping information |
| `spec` | Desired state |
| `status` | Observed state |

You want three replicas. Currently, only two are ready. A **controller** is a program that repeatedly observes the system and acts to bring actual state toward desired state. This process is called **reconciliation**.

```text
       Desired state
        3 replicas
             │
             ▼
        Controller ◄─────────┐
             │               │
             ▼               │
       Take action           │
             │               │
             ▼               │
       Observe state ────────┘
```

Two ready replicas could mean the third Pod is still starting. The controller needs to examine what already exists before deciding whether to create anything. That matters when events are repeated or delayed.

### How clients interact with objects

| Operation | HTTP method | Purpose |
|---|---|---|
| Get | GET | Retrieve one object |
| List | GET | Retrieve a collection |
| Watch | GET | Subscribe to changes |
| Create | POST | Create an object |
| Update | PUT | Replace an object |
| Patch | PATCH | Modify specific fields |
| Delete | DELETE | Request removal |

```http
GET /api/v1/namespaces/production/pods
```

This lists Pods in the production namespace. Append a Pod name to read one object. A Deployment lives under a different API group, so the corresponding path is `/apis/apps/v1/namespaces/production/deployments/payment-service`.

## 2. List-Watch Pattern

Imagine the dashboard expands to display 100,000 Pods across the cluster. How do you keep it updated?

### Polling

Every five seconds, fetch all 100,000 Pods.

```text
Dashboard                     API Server
    │                             │
    │──── Give me all Pods ──────►│
    │◄──── 100,000 Pods ──────────│
    │                             │
    │       5 seconds later       │
    │                             │
    │──── Give me all Pods ──────►│
    │◄──── 100,000 Pods ──────────│
```

Even if one Pod changed, you transfer everything again. That's 1.2 million Pod representations every minute for a single dashboard.

### List once, then watch

Retrieve the collection, store it locally and subscribe to incremental changes.

```text
Dashboard                     API Server
    │                             │
    │──────── LIST ──────────────►│
    │◄── 100,000 Pods + v120 ────│
    │                             │
    │──── WATCH from v120 ───────►│
    │                             │
    │◄──── ADDED Pod A ───────────│
    │◄──── MODIFIED Pod B ────────│
    │◄──── DELETED Pod C ─────────│
```

| Event | Action |
|---|---|
| `ADDED` | Insert the object into the local cache |
| `MODIFIED` | Update the cached object |
| `DELETED` | Remove the object |
| `BOOKMARK` | Advance the synchronization checkpoint without changing an object |
| `ERROR` | Inspect the failure and choose a recovery action |

This resembles taking a database snapshot and then consuming its change log. The important question is where the stream begins.

See [[list-watch-pattern|List-Watch Pattern]], [[data-replication|Data Replication]] and [[ZooKeeper]].

## 3. Resource version

**What happens if something changes between completing the list request and establishing the watch connection?**

```text
10:00:00    LIST returns Pods A, B, C
10:00:01    Pod B gets deleted
10:00:02    WATCH connection established
```

If the watch only delivers future events, you missed the deletion. Your dashboard incorrectly believes Pod B still exists.

Kubernetes solves this using `resourceVersion`. The server gives the list a checkpoint. The client asks for changes after that checkpoint, including changes that occurred before the new connection opened.

```text
v120    LIST returns A, B, C
v121    Pod B deleted
v122    Pod D created

        WATCH requested from v120
                   │
                   ▼
        Replay deletion of B
        Replay creation of D
                   │
                   ▼
        Local state = A, C, D
```

```http
GET /api/v1/pods?watch=true&resourceVersion=120
```

Keep the same scope and filters as the original list. The examples use short version strings for clarity. Pass the server's value back unchanged.

### Object version vs collection version

Consider this abbreviated response from a different list.

```json
{
  "metadata": { "resourceVersion": "120" },
  "items": [
    { "metadata": { "name": "pod-a", "resourceVersion": "93" } },
    { "metadata": { "name": "pod-b", "resourceVersion": "105" } }
  ]
}
```

| Version | Meaning |
|---|---|
| `93` | Pod A last changed at this revision |
| `105` | Pod B last changed at this revision |
| `120` | The collection represents state at this revision |

Start watching from **120**, even though neither object has that version. A Pod could have been deleted at revision 119. None of the remaining objects would tell you that. Even an empty collection can have a checkpoint.

### What happens if you disconnect?

Kubernetes retains historical changes for a limited period. After processing an event, save the checkpoint. On reconnect, resume from the last processed version. If the server has discarded the history you need, it can return `410 Gone`.

```text
      410 Gone
          │
          ▼
  Discard stale cache
          │
          ▼
     LIST again
          │
          ▼
  Obtain new version
          │
          ▼
    Resume WATCH
```

A fresh list restores current state. If a Pod appeared and disappeared entirely during the outage, it won't appear in that list. An audit trail therefore needs a separate way to retain history.

See [[resource-version|Resource Version]].

## 4. Consistent snapshot pagination

Imagine a cluster containing one million Pods. Returning everything in one response can consume considerable memory. Ask for a page at a time.

```http
GET /api/v1/pods?limit=500
```

The response might include the following metadata.

```json
{
  "metadata": {
    "resourceVersion": "120",
    "continue": "abc123"
  }
}
```

Pass the continuation token back to fetch the next page.

```http
GET /api/v1/pods?limit=500&continue=abc123
```

### What if the cluster changes between pages?

Shrink the example to five Pods and a page size of two.

```text
Version 120     [A, B, C, D, E]
Page 1          [A, B]

Meanwhile       C gets deleted
                F gets created

Current state   [A, B, D, E, F]
```

Kubernetes continues serving pages from the original snapshot.

```text
Page 1 → [A, B]    v120
Page 2 → [C, D]    v120
Page 3 → [E]       v120
```

Why return C after it was deleted? The client asked for the entire set as it existed at version 120. After receiving the last page, it starts watching from that version. The deletion of C and addition of F bring its local copy to `[A, B, D, E, F]`.

| Parameter | Question it answers |
|---|---|
| `continue` | Where should I resume reading within this snapshot? |
| `resourceVersion` | From which point should I track changes? |

Stop when the continuation token is empty. If it expires and you need one coherent result, restart pagination. A replacement token can lead into a newer snapshot.

Ordinary [[cursor-based-pagination|Cursor-Based Pagination]] gives you a position in an ordered result. [[consistent-snapshot-pagination|Consistent Snapshot Pagination]] also fixes which versions of the records belong to that result.

## 5. Optimistic concurrency control

Two developers read the same Deployment.

```yaml
replicas: 3
image: payment:v1
resourceVersion: "10"
```

Alice wants to update the image. Bob wants to increase the replica count.

```text
          Alice                  Bob
            │                     │
        Read v10              Read v10
            │                     │
       image → v2            replicas → 5
            │                     │
        Write v10                 │
            │                     │
         Success                  │
       Now at v11                 │
            │                 Write v10
            │                     │
            │               409 Conflict
```

Why reject Bob's request? His local copy still contains `payment:v1`. Saving the entire object would undo Alice's update. This is the **lost update problem**.

The API server checks Bob's supplied object version as part of the replacement. Because the current version has changed, Bob needs to fetch the latest object, check whether his change still makes sense, and reapply it to the new copy. Simply pasting the latest version onto his old document would undo Alice's work.

The final result could look like this.

```yaml
replicas: 5
image: payment:v2
resourceVersion: "12"
```

### Why call it optimistic?

You assume conflicts will be uncommon, let readers work concurrently and check their assumptions when they write. A similar database operation would be a conditional update.

```sql
UPDATE deployments
SET replicas = 5,
    version = version + 1
WHERE id = 1 AND version = 10;
```

If zero rows are affected, the expected version may have changed or the row may have disappeared. Checking and writing in one operation closes the window in which another writer could slip in.

See [[optimistic-concurrency-control|Optimistic Concurrency Control]].

## 6. Server-Side Apply

What if multiple independent systems legitimately manage different fields of the same Deployment?

```text
Deployment
│
├── image: payment:v2       ← CI/CD pipeline
├── replicas: 5             ← Autoscaler
└── memory: 512Mi           ← Platform team
```

Server-Side Apply lets each manager submit the fields it intends to maintain. Kubernetes records field management in `metadata.managedFields`. The release pipeline can deploy a new image while leaving the replica count to the autoscaler.

If the pipeline also declares three replicas while the autoscaler manages a value of five, apply can report a conflict. Retrying the same request won't settle the disagreement. The pipeline can leave replicas to the autoscaler, agree on the value, or deliberately take over management.

| Question | Optimistic concurrency | Server-Side Apply |
|---|---|---|
| What does the server check? | Object revision | Field ownership and intended values |
| What causes a conflict? | The object changed since the read | Another manager owns a field you want to change |
| How do you resolve it? | Reread and recompute | Resolve ownership or competing intent |
| When is it useful? | Computing a new value from current state | Maintaining desired configuration |

For example, “add two replicas to the current count” requires reading and checking the current value. “Keep the image at payment:v2” is a declaration a release manager can apply.

See [[server-side-apply|Server-Side Apply]].

## 7. PUT vs PATCH vs Apply

| Mechanism | Behaviour |
|---|---|
| PUT | Replace the entire object |
| JSON Patch | Execute ordered operations, including tests of existing values |
| JSON Merge Patch | Merge a partial JSON document |
| Strategic Merge Patch | Merge using Kubernetes schema rules for supported built-in resources |
| Server-Side Apply | Declare desired fields with ownership tracking |

To set replicas to five, a JSON Merge Patch could contain just the following.

```json
{
  "spec": {
    "replicas": 5
  }
}
```

This avoids sending the entire object. Watch out for arrays. JSON Merge Patch replaces an array as a whole, so submitting a partial container list could remove other containers.

## 8. Deletion and finalizers

Imagine a resource that manages a cloud load balancer. If Kubernetes immediately removes the resource, who cleans up the external load balancer? You could end up paying for an abandoned resource.

A **finalizer** is an entry that blocks final removal until the responsible component completes cleanup and removes that entry.

```text
       DELETE request
              │
              ▼
    Set deletionTimestamp
              │
              ▼
    Controller performs cleanup
              │
              ▼
    Controller removes finalizer
              │
              ▼
    Final removal once all cleanup
    and grace conditions are met
```

Multiple finalizers can exist. Kubernetes does not enforce their execution order. If the controller responsible for one of them stops running, the object can remain in `Terminating`. Removing the entry manually can leave the external resource behind.

## 9. Other useful concepts

| Concept | What it solves |
|---|---|
| Watch bookmarks | Advance a checkpoint even when matching objects rarely change. Delivery has no fixed schedule |
| Streaming lists | Deliver initial state and subsequent changes through one stream. Initial ADDED events can represent existing Pods |
| Sharded watches | Divide large watch workloads across controller replicas on supported servers |
| Dry run | Preview a write with `dryRun=All` without persisting it |
| Field validation | Detect invalid types and control how unknown or duplicate fields are handled |
| Response compression | Reduce network bandwidth |
| Protobuf | Offer a compact binary representation for supported resources |
| Metadata-only fetches | Skip object contents when only names, labels or other metadata are needed |
| Watch cache | Reduce repeated reads against the API server's underlying storage |

## How everything fits together

Imagine turning the dashboard into a controller. It now has to decide when to act as well as what to display.

```text
                  Kubernetes API Server
                           │
                           ▼
                   LIST resources
                           │
                  Paginate consistently
                           │
                           ▼
                 Build local cache
                           │
                           ▼
                WATCH from version
                           │
              ┌────────────┴────────────┐
              ▼                         ▼
         Receive event            Connection lost
              │                         │
              ▼                         ▼
         Update cache             Resume or relist
              │
              ▼
       Reconcile state
              │
              ▼
       Write if needed
              │
       ┌──────┴──────┐
       ▼             ▼
    Success       Conflict
                     │
                     ▼
             Resolve and retry
```

The local copy can fall behind between observation and action. That's why even a controller with a healthy watch still needs conflict handling when it writes.

## What to remember for system design interviews

| Kubernetes concept | General distributed systems concept |
|---|---|
| List + Watch | Snapshot followed by change data capture |
| Resource version | Versioning and synchronization checkpoints |
| Continuation token | Cursor-based pagination |
| Consistent pagination | Snapshot consistency |
| 409 Conflict on stale replacement | Optimistic locking |
| 410 Gone on expired watch | Recovery after history expires |
| Server-Side Apply | Field-level ownership |
| Finalizers | Asynchronous resource cleanup |
| Reconciliation | Feedback control loops |
| Watch cache | Read optimization and storage offloading |

**The key design decision** is where to resume after a gap. A page token resumes a read, a collection version resumes a watch, and an object version protects a write. Each answers a different question about the same changing system.
