---
title: "Web Caching"
type: concept
tags: [caching, web, performance, cdn]
created: 2026-05-08
sources: ["https://aws.amazon.com/caching/", "https://www.freecodecamp.org/news/http-caching-in-depth-part-1-a853c6af99db/", "https://www.freecodecamp.org/news/an-in-depth-introduction-to-http-caching-cache-control-and-vary/"]
---

# Web Caching

**Definition:** Caching web artifacts (HTML, JavaScript, images, video) to reduce latency, server load, and bandwidth — applied on both client side and server side.

## Server-Side Web Caching

- Uses a **web proxy** or reverse proxy that retains web responses from servers it sits in front of
- Reduces server load and response latency
- Common implementations: CDNs, reverse proxies (Nginx, HAProxy), [[amazon-cloudfront|Amazon CloudFront]]

## Client-Side Web Caching

- **Browser caching** — retains cached versions of previously visited web content
- Controlled via HTTP cache headers:
  ```
  Cache-Control: public, max-age=31536000
  ```
- Reduces repeat requests for the same assets

## The Web Caching Stack

| Level | Mechanism | Example |
|-------|-----------|---------|
| Browser | Local cache on device | Chrome disk cache |
| CDN Edge | Global edge servers | [[amazon-cloudfront\|Amazon CloudFront]] |
| Reverse Proxy | Caching proxy before app servers | Nginx, Varnish |
| Web Server | Application-level cache | Redis session store |

## Browser Caching Specifics

Browser HTTP cache stores resources on the user's filesystem. On a cache hit, there is zero network activity — no DNS, no TCP, no TLS. However:
- **No server-initiated invalidation** — developers cannot force browsers to evict content
- **Browsers apply heuristics** when Cache-Control headers are absent — often unpredictable
- **Users can disable/flush** the cache at will
- **Multiple cache layers** (Service Worker, Memory Cache, Disk Cache, Push Cache) interact in complex ways
- **HTML cached cautiously** — typically minutes at most, since it's the entry point for all other resources

See [[browser-caching|Browser Caching]] for the full treatment.

## Cache-Control for Web Caching

Web caching behavior is governed by the [[Cache-Control]] header:

```http
# Static asset — cache in browser and CDN for a year
Cache-Control: public, max-age=31536000, immutable

# HTML page — always revalidate
Cache-Control: no-cache
```

The `public` vs `private` distinction is critical for web caches:
- **`public`** — any cache may store (browser, CDN, proxy)
- **`private`** — only browser cache may store (default)

### Representations and the Vary Header

Content negotiation means the same URL can serve different representations. The [[vary-header|Vary Header]] tells caches which headers to differentiate on:

```http
Vary: Accept-Encoding, Accept-Language
```

Without Vary, a compressed response could be served to a browser that doesn't support compression. See [[vary-header|Vary Header]] for normalization and combinatorial explosion considerations.

## Key Benefits

- Eliminates disk reads for cached assets
- Reduces server CPU/memory load
- Dramatically faster page loads for end users
- Bandwidth savings

## Related Pages

- [[Caching]], [[CDN]], [[amazon-cloudfront|Amazon CloudFront]], [[Reverse Proxy]], [[HTTP]], [[http-caching|HTTP Caching]], [[browser-caching|Browser Caching]], [[proxy-cache|Proxy Cache]], [[Cache-Control]], [[vary-header|Vary Header]]
