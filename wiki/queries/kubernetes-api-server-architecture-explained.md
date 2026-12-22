---
title: "Kubernetes API Server Architecture Explained"
type: query
tags: [distributed-systems, api, networking]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/master/ARCHITECTURE.md", "https://kubernetes.io/docs/reference/using-api/api-concepts/", "https://github.com/kubernetes/apiserver/blob/master/pkg/server/config.go", "https://github.com/kubernetes/kubernetes/blob/master/pkg/registry/apps/deployment/strategy.go"]
---

# Kubernetes API Server Architecture Explained

[[Kubernetes]] · [[kubernetes-api-concepts-explained|Client-side API walkthrough]] · [Architecture document](https://github.com/kubernetes/apiserver/blob/master/ARCHITECTURE.md)

Why can a successful scaling request leave you with only three running replicas when you asked for five?

Imagine Alice runs this command against a healthy three-replica Deployment.

```bash
kubectl scale deployment payment-service --replicas=5 -n production
```

**The write succeeds when Kubernetes records the desired count.** Getting five ready replicas requires other programs to observe that change and act. If there is no room on the nodes, the request can succeed while two new Pods stay Pending.

```text
Alice → API server → etcd stores desired replicas = 5
                       │
                 change stream
                       ↓
           API server watch cache → controllers
                                      │
                        more API writes and observations
                                      ↓
                          eventually 5 ready replicas
```

The [[kubernetes-api-concepts-explained|client walkthrough]] explains how to read a snapshot, watch changes and write safely. Here we follow the server that makes those guarantees possible. All names, revisions and capacity figures are illustrative.

## 1. Server composition — who serves the URL?

A router with one hard-coded handler per resource works until a team wants to add PostgreSQL databases or live metrics. Rebuilding Kubernetes for every extension would force each team to maintain its own distribution.

The `kube-apiserver` process composes three instances of `GenericAPIServer`. Each can serve a request or pass it to the next handler in the same process. The diagram shows routing decisions for resource requests, omitting discovery and other special endpoints.

```text
                        Aggregator
                         ├─ remote APIService → proxy to extension server
                         ↓ local delegation
                     Built-in APIs
                         ├─ apps/v1 deployments → Deployment REST storage
                         ↓ unmatched path
                   API extensions
                         ├─ registered custom resource → dynamic handler
                         └─ unknown path → 404
```

Startup options populate configuration objects. Each server can reuse HTTP serving, security, discovery and lifecycle machinery while installing its own APIs. [CreateServerChain](https://github.com/kubernetes/kubernetes/blob/master/cmd/kube-apiserver/app/server.go) assembles the delegation chain.

### Built-in resources

```http
GET /apis/apps/v1/namespaces/production/deployments/payment-service
```

The group is `apps`, version `v1`, namespace `production`, resource `deployments` and object name `payment-service`. Kubernetes ships the Go types and storage behavior for this resource. The built-in server also handles the core group, whose URLs start with `/api/v1`, including Pods and Services.

### CustomResourceDefinitions

Suppose the payments team wants a PostgreSQL cluster. An administrator installs a CustomResourceDefinition (CRD) specifying a group, names, scope, versions and schema. Once established, it gives the server enough information to expose a new resource dynamically. A developer can submit an instance like this.

```yaml
apiVersion: database.example.com/v1
kind: PostgresCluster
metadata:
  name: payment-db
  namespace: production
spec:
  replicas: 3
  storage: 100Gi
  version: "16"
```

The collection now lives at `/apis/database.example.com/v1/namespaces/production/postgresclusters`. Kubernetes provides storage, reads, writes and watches. A schema can require at least one replica.

With only the CRD installed, the cluster can contain one valid database request and zero PostgreSQL processes. A **controller** must watch those requests and create or update StatefulSets, volumes and Services. A controller implementing operational knowledge such as failover and recovery is a common example of the operator pattern.

### Aggregated APIs

Live CPU usage is different. A metrics provider can answer from recent measurements. Writing every sample into etcd as a custom resource would add storage work. An `APIService` can register a group and version such as `metrics.k8s.io/v1beta1` with a backing Service. The aggregator resolves the Service and proxies requests to Metrics Server.

| Decision | CRD | Aggregated API |
|---|---|---|
| Who implements the HTTP API? | Kubernetes | Extension server |
| Where does data live? | Kubernetes-managed storage | Provider chooses |
| When does it fit? | Standard resource operations with a schema | Computed responses, specialized operations or storage |
| What must the team run? | A controller if the resource needs behavior | An available API server |

See [API aggregation](https://kubernetes.io/docs/concepts/extend-kubernetes/api-extension/apiserver-aggregation/).

## 2. Handler chain — can this request proceed?

`kubectl scale` normally targets the dedicated `/scale` subresource. To examine the ordinary Deployment update path, follow an equivalent change using a direct, conditional merge patch. The two operations can have different permissions.

```http
PATCH /apis/apps/v1/namespaces/production/deployments/payment-service
Authorization: Bearer <token>
Content-Type: application/merge-patch+json

{"metadata":{"resourceVersion":"120"},"spec":{"replicas":5}}
```

A handler can wrap another handler, inspect the request and either return early or call the next handler. This simplified Go sketch illustrates the nesting.

```go
handler := deploymentHandler
handler = authorize(handler)
handler = flowControl(handler)
handler = authenticate(handler)
```

The last wrapper runs first. The architecture document's sequence diagram places authorization before flow control. In the [default implementation](https://github.com/kubernetes/apiserver/blob/master/pkg/server/config.go#L1078-L1135), when API Priority and Fairness is enabled, the incoming request reaches that filter before the main authorization filter. Other wrappers are omitted here.

1. **Authentication** verifies credentials such as a certificate or token. The request context now identifies Alice and her groups.
2. **Priority and Fairness** classifies the request and decides when it can use server capacity.
3. **Authorization** checks whether Alice can patch Deployments in production. An authorizer can allow, deny or pass the decision along. Without a grant, access is denied.
4. **Routing and decoding** select the operation and construct a candidate object. A merge patch needs the current object to determine the proposed result.
5. **Admission and resource checks** decide what may be saved. Admission participates in resource handling, as illustrated in the [update handler](https://github.com/kubernetes/apiserver/blob/master/pkg/endpoints/handlers/update.go#L115-L216).

The method, path and identity are enough for the usual authorization decision. Rejecting a forbidden operation here saves the cost of decoding a potentially large object.

### Why prioritize requests?

A dashboard producing 10,000 requests per second can occupy capacity that kubelets and controllers need. Even equal request rates can impose very different loads. A two-second collection read lasts as long as 1,000 sequential two-millisecond reads.

A `FlowSchema` classifies traffic. A `PriorityLevelConfiguration` governs concurrency and queuing. Imagine 100 units of capacity with nominal shares of 50 for critical work, 30 for controllers and 20 for dashboards. Actual APF uses seats, work estimates, queues and configurable borrowing. Excess requests may wait or receive HTTP 429. See [API Priority and Fairness](https://kubernetes.io/docs/concepts/cluster-administration/flow-control/).

### Why check the object after checking permission?

Alice may have permission to patch Deployments yet request 50,000 replicas. Suppose a company policy caps production Deployments at 100.

- Mutating admission can add an ownership label such as `owner: payments-team`.
- Resource logic can preserve the existing status and reject negative replica counts.
- Validating admission can enforce the company limit against the resulting object. If a mutator changes five to 500, the validator sees 500.

The distinction matters when debugging. A permission change cannot make a negative replica count valid. See [Admission controllers](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/).

## 3. API registration — how does Go code become an endpoint?

Implementing every verb separately for a hundred resources would duplicate decoding, persistence, conflict handling and watch support. Kubernetes separates type knowledge, resource rules and reusable operations.

```text
Go types + generated helpers → runtime.Scheme ──────────┐
                                                       ↓
Deployment strategy → genericregistry.Store → APIGroupInfo
                                                       ↓
                                  InstallAPIGroup → APIInstaller
                                                       ↓
                                              HTTP routes
```

### Scheme and type identity

Go needs a concrete type to decode an object. A `runtime.Scheme` maps registered kinds to Go types and back. One scheme can contain registrations from multiple groups.

| Identifier | Example | Question |
|---|---|---|
| GroupVersionResource (GVR) | apps / v1 / deployments | Which resource does this URL address? |
| GroupVersionKind (GVK) | apps / v1 / Deployment | Which type represents this object? |

```go
gvk := schema.GroupVersionKind{
    Group: "apps", Version: "v1", Kind: "Deployment",
}
obj, err := scheme.New(gvk)
```

### Conversion and versioning

Imagine a hypothetical API with `spec.replicas` in v1 and `spec.scaling.desiredCount` in v2. Both clients need the same validation. With direct conversion between every ordered pair of (n) external versions, there are up to `n × (n − 1)` conversion directions. Ten versions give 90.

A common internal representation gives each external version two directions, one in and one out. Ten versions give 20. Built-in APIs commonly use this hub-and-spoke model.

```text
client version → internal Go object → business rules → storage version → etcd
```

The internal type is convenient for computation. The storage version determines how the object is serialized. If a version lacks a field, conversion still needs an explicit decision about preserving information.

### Defaults and copies

An omitted Deployment replica count defaults to one. An explicit zero requests a scale-down. A plain Go integer has zero as its initial value, so Kubernetes uses a pointer here.

| Input | Decoded field before defaulting | Result |
|---|---|---|
| Omitted | nil | 1 |
| Explicit zero | Pointer to 0 | 0 |
| Explicit five | Pointer to 5 | 5 |

Pointers also explain why copying a struct by value can be dangerous. Suppose two requests see the same cached Deployment. A shallow copy still shares its replica pointer. Changing the pointed-to value could make another reader see five even if validation later rejects the write.

```go
candidate := cachedDeployment.DeepCopy()
*candidate.Spec.Replicas = 5
```

Generated deep copies isolate nested pointers, maps and slices. Kubernetes also generates conversion helpers, defaulting calls, declarative validation and OpenAPI definitions. Developers supply domain-specific rules where structural generation is insufficient.

### Strategy and generic storage

Suppose Alice requests five replicas and also submits `status.readyReplicas: 5`. Only three are ready. The [Deployment update strategy](https://github.com/kubernetes/kubernetes/blob/master/pkg/registry/apps/deployment/strategy.go#L120-L145) preserves the existing status on an ordinary update.

```go
newDeployment.Status = oldDeployment.Status
```

The separate `/status` operation has its own update behavior and permissions. A controller can report observations without replacing the desired configuration.

The [Deployment storage implementation](https://github.com/kubernetes/kubernetes/blob/master/pkg/registry/apps/deployment/storage/storage.go) configures a [generic store](https://github.com/kubernetes/apiserver/blob/master/pkg/registry/generic/registry/store.go) with resource-specific constructors and strategies. The store coordinates common lifecycle operations. The underlying storage interface handles persistence.

REST storage describes the operations a resource implements, such as getting, listing, creating and watching. `APIGroupInfo` bundles the scheme, version priorities and a map from versions and resource names to those implementations. During installation, `APIInstaller` uses their capabilities to expose routes. A read-only resource can expose GET without DELETE.

## 4. Watch cache — how do hundreds of observers share work?

Imagine 500 clients each watching all 100,000 Pods. At 100 changes per second and 2 KB per event, independent delivery to every observer costs roughly `500 × 100 × 2 KB = 100 MB/s` before protocol overhead.

```text
etcd → shared resource watch → API server cache ┬→ controller A
                                               ├→ controller B
                                               └→ dashboard
```

Each API server replica maintains its own caches. In this example a shared watch brings 100 events per second into one server for this resource. The server still has to deliver 50,000 matching events per second to its clients. Fan-out moves that repeated work away from etcd.

### Why store both objects and events?

The classic [[list-watch-pattern|List-Watch Pattern]] begins with a snapshot and resumes from its collection checkpoint.

| Revision | Event | Current objects |
|---|---|---|
| 120 | Initial list | A, B, C |
| 121 | B modified | A, B′, C |
| 122 | D created | A, B′, C, D |
| 123 | A deleted | B′, C, D |

A new dashboard needs the last column. A controller reconnecting from 122 needs the deletion of A. Current objects alone cannot tell it what disappeared. The cache therefore retains recent history as well as current state.

Some requests can fall back to storage. If required watch history has expired, the client can receive `410 Gone`. Replace the local state with a fresh list and resume from its checkpoint. Merging the fresh list into the stale copy would leave A behind.

### How can a cache serve a consistent read?

Alice's write has reached etcd at revision 121. The Deployment cache is still at 120. Immediately reading memory would return three replicas.

1. For a supported consistent read, establish a current revision from etcd, here 121.
2. Wait until the cache has processed changes through at least 121.
3. Serve the requested view from memory. For a large list this avoids retrieving every object from etcd again.

Availability depends on the operation, server version, features and storage support. See [API resource versions](https://kubernetes.io/docs/reference/using-api/api-concepts/#resource-versions).

What if the last Deployment change was at 121 but unrelated writes advanced etcd to 5000? Storage progress notifications can establish that the watch has caught up even without a Deployment change. Client-facing watch bookmarks likewise let consumers advance a checkpoint without changing an object. Their delivery has no fixed schedule.

**The object's last change and the stream's progress answer different questions.** See [[resource-version|Resource Version]] and the [watch cache implementation](https://github.com/kubernetes/apiserver/tree/master/pkg/storage/cacher).

## 5. Conflict resolution — what if two writers race?

Rewind to revision 120. Alice and Bob both read three replicas and image `payment:v1`. Alice upgrades the image. Bob scales to five using a full copy he read earlier.

```text
Alice reads 120                    Bob reads 120
Alice writes payment:v2
Storage advances to 121
                                   Bob replaces using 120 → 409 Conflict
                                   Bob reads 121, changes replicas only
                                   Bob retries → payment:v2 and 5 replicas
```

Bob's old copy still contained `payment:v1`. Merely pasting the latest version onto that copy would undo Alice's release. He must reapply his intended change to the fresh object.

### Why check at the storage layer?

Two API servers could both read 120 before either writes. A separate check followed by an unconditional write would let both succeed. For ordinary etcd-backed objects, the object revision corresponds to the key's modification revision. Storage can compare and write atomically.

```text
IF mod_revision(key) equals expected revision
    write the new value
ELSE
    report that the comparison failed
```

The server can retry some internal races. A stale client precondition still fails. This is [[optimistic-concurrency-control|Optimistic Concurrency Control]].

### PATCH can be unconditional

The architecture document overstates the version requirement. A merge patch containing only `{"spec":{"replicas":5}}` can set five without supplying a version. The patch in section 2 includes a precondition.

If the intent is **add two**, reading three and writing five unconditionally is unsafe. Bob may have already scaled to eight. A retry based on eight should request ten. See [Choosing an update mechanism](https://kubernetes.io/docs/reference/using-api/api-concepts/#choosing-an-update-mechanism).

### What if different teams own different fields?

With [[server-side-apply|Server-Side Apply]], the API server records field management in `metadata.managedFields`. A release pipeline can declare the image and leave replicas to an autoscaler. If the pipeline declares three while the autoscaler owns eight, apply can report a conflict.

| Conflict | What changed? | Recovery |
|---|---|---|
| Stale version | The read is outdated | Read again and recompute |
| Apply ownership | Managers disagree on a field | Omit the field, agree on the value or deliberately take ownership |

## 6. Discovery and OpenAPI — how can an old client use a new CRD?

The PostgreSQL CRD was installed today. Alice's `kubectl` was compiled months ago. It can still ask the server what exists.

| Question | Endpoint | Try it |
|---|---|---|
| Which API groups and versions exist? | `/api`, `/apis` | `kubectl api-versions` |
| Which resources, scopes and verbs are available? | `/apis/database.example.com/v1` | `kubectl api-resources` |
| Which fields and types are documented? | `/openapi/v2`, `/openapi/v3` | `kubectl explain deployment.spec.replicas` |

For built-in types, `openapi-gen` processes Go types, comments and declarations into generated definitions. The server uses `GetOpenAPIDefinitions` to publish schemas. CRDs contribute their own schemas. Discovery can advertise a supported verb even when Alice lacks permission to use it. A schema also cannot express every admission decision.

## 7. Security and observability — who changed production?

With mutual TLS, the client verifies the server certificate and the server verifies the client certificate. A kubelet can authenticate as a node. Authorization still limits its actions.

A Pod can use a projected [ServiceAccount token](https://kubernetes.io/docs/concepts/security/service-accounts/). For example, a verified token can identify the caller as `system:serviceaccount:production:payment-reader`. Verification includes checks such as signature, audience and expiration. Permission to read a ConfigMap is evaluated separately.

Suppose the payment service drops to zero replicas at 3 AM. A watch can tell a controller the count changed. An [audit policy](https://kubernetes.io/docs/tasks/debug/debug-cluster/audit/) can record the caller, verb, target, time and response code, including rejected attempts. The levels are None, Metadata, Request and RequestResponse. Recording bodies can expose sensitive information and increase storage costs. Evidence depends on the configured policy and retention.

## 8. Streaming — where does the shell run?

```bash
kubectl exec -it payment-pod -- sh
```

A watch mainly carries events from server to client. A shell needs input, output, terminal resizing and exit status. After authorization and protocol negotiation, an upgraded connection can carry multiple logical channels.

```text
kubectl ⇄ API server proxy ⇄ kubelet ⇄ container runtime ⇄ shell
```

Modern clients can use WebSockets. Older or compatibility paths can use SPDY. With a terminal, standard output and error are typically combined. The API server proxies the session to node-side components. The architecture document also discusses `attach`, `port-forward` and `UpgradeAwareProxyHandler`.

## Back to the payment service

Assume one active ReplicaSet, three healthy Pods and no concurrent rollout.

1. Alice's request passes the filters and reaches the Deployment handler. The candidate requests five replicas. The strategy preserves the three ready replicas reported in status.
2. The version check succeeds. The API server returns success with five desired and three ready. The watch stream makes the change observable.
3. The Deployment controller updates the ReplicaSet. The ReplicaSet controller observes three existing Pods and requests two more through the API.
4. The scheduler assigns feasible nodes. Kubelets start containers and report observations. Controllers update status as readiness changes.
5. Once both new Pods are ready, the Deployment can report five ready replicas.

**Three ready does not by itself prove two Pods are missing.** If five Pods already exist and two are starting, blindly creating two more would overshoot. Controllers inspect current state before acting.

### Predict the result when one component fails

| Change | Expected observation |
|---|---|
| Deployment controller stops | The desired count can persist while the ReplicaSet remains at three until reconciliation resumes. |
| Cache lags | A read requiring current data must establish freshness, use a suitable alternative or fail. |
| Two servers accept competing requests with the same version | The storage comparison protects the write. A stale client receives a conflict. |
| etcd loses quorum | New writes requiring consensus cannot complete. Existing workloads can continue running. |
| Metrics Server fails | `kubectl top` can fail while built-in Deployment reads still work. |

### Reading the code in order

1. [Server construction](https://github.com/kubernetes/kubernetes/blob/master/cmd/kube-apiserver/app/server.go) — find `CreateServerChain` and identify the delegation targets.
2. [HTTP filters](https://github.com/kubernetes/apiserver/blob/master/pkg/server/config.go) — read `DefaultBuildHandlerChain` from the outer wrappers inward.
3. [Deployment storage](https://github.com/kubernetes/kubernetes/blob/master/pkg/registry/apps/deployment/storage/storage.go) — follow the strategy into its [status preservation rule](https://github.com/kubernetes/kubernetes/blob/master/pkg/registry/apps/deployment/strategy.go).
4. [Generic store](https://github.com/kubernetes/apiserver/blob/master/pkg/registry/generic/registry/store.go) — trace `Update` from candidate preparation to conditional storage.
5. [Watch cache](https://github.com/kubernetes/apiserver/tree/master/pkg/storage/cacher) — follow a storage event through `cacher.go` and `watch_cache.go` to subscribers.

For a new component, ask **what state does it read, what can it write, and what makes it act again?** For a successful write, ask which fact is now durable and which outcome still depends on a controller.
