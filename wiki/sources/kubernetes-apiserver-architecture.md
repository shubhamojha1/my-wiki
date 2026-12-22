---
title: "apiserver Architecture"
type: source
tags: [distributed-systems, api]
created: 2026-12-22
sources: ["https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md", "https://kubernetes.io/docs/reference/using-api/api-concepts/", "https://github.com/kubernetes/apiserver/blob/master/pkg/server/config.go", "https://github.com/kubernetes/apiserver/blob/master/pkg/endpoints/handlers/update.go"]
---

# apiserver Architecture

[Kubernetes architecture document](https://github.com/kubernetes/apiserver/blob/5cc8cd0839c7722fe0af072f7903b80a0b938aeb/ARCHITECTURE.md) · [[kubernetes-api-server-architecture-explained|Worked example of scaling a payment service]]

[[kube-apiserver]] gives built-in resources and extensions a common API. Its design separates three decisions. Which server owns a path? Which operations does that resource implement? Which changes can this caller make safely? The answers explain how one endpoint can serve stored Deployments, custom database objects and live metrics.

## 1. Server composition

Command-line options populate configuration objects. The startup function `CreateServerChain` wires three instances of `GenericAPIServer` together inside one [[Kubernetes]] process. Each can handle a path or delegate it locally.

1. The aggregator serves registration objects and watches `APIService` registrations. For an externally served group and version it resolves the backing Service and proxies the request. [[api-aggregation|API Aggregation]] lets an extension compute results or choose its own storage.
2. The built-in server handles resources such as Pods under `/api/v1` and Deployments under `/apis/apps/v1`.
3. The extensions server manages [[custom-resource-definitions|CustomResourceDefinitions]] and dynamically serves their instances. An unrecognized resource path at the end of the chain yields HTTP 404.

The routing distinction matters during an outage. A request for live metrics can depend on a remote server even when ordinary Deployment reads work.

## 2. Handler chain

HTTP middleware wraps the resource handlers. An authenticator establishes identity from credentials such as a certificate or bearer token. [[api-priority-and-fairness|API Priority and Fairness]] classifies traffic and controls concurrent work. Authorizers such as RBAC, Node and Webhook evaluate the caller, verb and target. A decision of “no opinion” passes evaluation onward. Access requires an allow decision.

The server can reject a forbidden write before decoding its body into an API object. For a permitted update, the endpoint constructs the proposed object. [[admission-control|Admission Control]] can modify that proposal and enforce policy before persistence. Pod Security Admission is one example.

**Implementation detail.** The document diagrams authorization before flow control. The [default handler builder](https://github.com/kubernetes/apiserver/blob/master/pkg/server/config.go#L1078-L1135) wraps the main authorization handler with flow control when enabled. The outer wrapper runs first. The [update handler](https://github.com/kubernetes/apiserver/blob/master/pkg/endpoints/handlers/update.go#L115-L216) also shows how decoding and admission participate in the operation.

## 3. API group registration

Consider a request to update the Deployment named `payment-service`. The plural resource in the URL selects an operation. The kind in the representation identifies a data type. Registration connects those two pieces before any request arrives.

| Component | Work it does |
|---|---|
| `runtime.Scheme` | Maps group, version and kind to Go types and back. Registers conversions, defaults and generated validation where supported. |
| Resource strategy | Prepares and validates a particular kind of change. For example, a normal Deployment update preserves the previous status. |
| `genericregistry.Store` | Implements reusable resource operations using the strategy and an underlying storage interface. |
| `APIGroupInfo` | Collects the scheme, preferred versions and storage implementations by version and resource. |
| `InstallAPIGroup` and `APIInstaller` | Turn the registered operations into HTTP routes. |

Developers define Go types and generate repetitive helpers. Deep copies keep a proposed change from modifying shared cached data. Defaulting fills omitted values while preserving intentional zeroes where the type distinguishes them. Converting external versions through a shared internal type lets several representations use the same business rules. The serialized storage version can differ from the internal Go type.

## 4. Watch cache

A separate storage watch for every controller would repeat work at [[etcd]]. Each server can maintain a [[watch-cache|Watch Cache]] for a resource, starting with a collection snapshot and following changes from its checkpoint. Current objects answer lists. Recent events let reconnecting watchers catch up.

A consistent cache read needs evidence of freshness. For a supported read the server can obtain a current storage revision, wait for the cache to process changes through it, and return objects from memory. Storage progress notifications let the cache advance even during quiet periods. Client-facing bookmarks similarly convey stream progress without editing individual objects.

Some requests can use storage directly. When the history needed for a watch has expired, the client may get HTTP 410 and must rebuild its snapshot. See [[list-watch-pattern|List-Watch Pattern]].

## 5. Conflict resolution

Two clients can read the same Deployment and edit it independently. A conditional write supplies its expected [[resource-version|Resource Version]]. For an ordinary etcd-backed object this reflects the key's last modification revision. Comparing and writing atomically avoids a race between checking and saving. A stale version yields HTTP 409. Reread the latest object and recompute the intended change.

**Qualification.** The document describes PATCH as requiring a version. The [API reference](https://kubernetes.io/docs/reference/using-api/api-concepts/#choosing-an-update-mechanism) allows unconditional patches. Setting replicas to five and adding two to the current count have different requirements. The increment depends on the value read and needs protection against a concurrent change.

[[server-side-apply|Server-Side Apply]] records field managers in `metadata.managedFields`. A release tool can manage the image while the autoscaler manages replicas. Competing declarations about the same field require an ownership decision. A fresh read alone cannot settle that disagreement.

## 6. Discovery and OpenAPI

Discovery endpoints such as `/apis` advertise groups, versions, resources and supported operations. A client can discover a newly installed type without a rebuild. OpenAPI describes fields, types and published constraints. For built-ins, `openapi-gen` turns Go definitions, comments and annotations into generated definitions. The server assembles them at runtime for `/openapi/v2` and `/openapi/v3`. A supported verb still requires permission, and admission can enforce additional rules.

## 7. Security and observability

Mutual TLS lets clients and servers verify each other's certificates. The API server can issue and validate signed ServiceAccount tokens for workloads and publish issuer information. Authentication establishes an identity that authorization then evaluates.

Audit policy controls which stages and details of an operation are recorded. A watcher can observe the replica count dropping to zero. An audit record can identify who requested it and whether the server accepted it. Retaining request bodies can expose sensitive data.

## 8. Streaming protocols

An interactive shell must carry keystrokes toward a container and output back to the client. For operations such as `exec`, `attach` and `port-forward`, the server can upgrade the HTTP connection and proxy WebSocket traffic. The document points to `UpgradeAwareProxyHandler`. For a Pod shell, execution occurs through the node's kubelet and container runtime. An ordinary watch needs only a stream of events back to the client.

## Key takeaways

- Follow the URL to find the responsible server, then follow the resource's registered storage and strategy to find its behavior.
- Check the freshness of a read separately from the safety of a subsequent write.
- A successful Deployment update records desired state. Controllers must still observe it and act before the requested replicas become ready.
