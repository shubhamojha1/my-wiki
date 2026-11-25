---
title: "OSI Layer 7: Application"
type: concept
tags: [osi-model, networking, layer-7]
created: 2026-04-28
sources: ["algomaster-osi-model"]
---

# OSI Layer 7: Application

**Layer 7** of the OSI model is the layer users interact with directly, handling high-level application protocols and user-facing actions.

## Responsibility

- User-facing protocols and actions
- Application-level functions like authentication
- High-level network services

## Key Details

- Hosts all user-facing protocols
- Most visible to end users
- Note: Modern protocols often consolidate Session (L5) and Presentation (L6) into this layer

## Examples

- HTTP/HTTPS (web requests)
- DNS (domain name resolution)
- SMTP/IMAP (email)
- FTP/SFTP (file transfer)
- SSH (remote access)
- gRPC (high-performance RPC)
- WebSocket (full-duplex communication)
- DHCP (IP address assignment)

## Related Concepts

- [[algomaster-osi-model|OSI Model]] — The 7-layer framework this layer belongs to
- [[DNS]] — Domain Name System
- [[HTTP]] — Hypertext Transfer Protocol
- [[OSI Layer 6 Presentation|OSI Layer 6: Presentation]] — The layer below