---
title: "Data Modeling for System Design Interviews"
type: source
tags: [system-design, database, schema-design, interview]
created: 2026-07-10
sources: ["https://www.hellointerview.com/learn/system-design/core-concepts/data-modeling"]
---

# Data Modeling for System Design Interviews

Source: [[hello-interview|Hello Interview]] core-concepts guide.

## Framing

Consistent with the companion API design, caching, and sharding guides in this series, the article scopes data modeling to interview standards: "clear, functional, and aligned with your system's requirements," not a fully normalized schema diagram. It surfaces twice in the interview's delivery framework — core entities during requirements gathering, then a basic schema (fields, relationships, indexing/partitioning notes) during high-level design.

This wiki already has deep reference coverage of every database type and schema-design mechanic the article touches — [[relational-model|Relational Model]], [[NoSQL]], [[document-database|Document Database]], [[key-value-store|Key-Value Store]], [[wide-column-store|Wide-Column Store]], [[graph-database|Graph Database]], [[primary-key|Primary Key]], [[foreign-key|Foreign Key]], [[database-index|Database Index]], [[data-denormalization|Data Denormalization]], [[database-sharding|Database Sharding]] all cover their topics in more depth than this article does. What the article adds isn't new mechanics but an interview-specific *methodology* layered on top — captured in the new [[data-modeling|Data Modeling]] page rather than duplicated across the existing reference pages.

## New Ground: The Default-to-SQL Framework

The article's sharpest point: the interview failure mode isn't choosing the wrong database, it's over-selecting an exotic one to look sophisticated. Its concrete corrective — even Facebook models its social graph in MySQL, and LinkedIn/Twitter use SQL for core relationship data — directly counters the temptation the wiki's own [[graph-database|Graph Database]] page could otherwise encourage by presenting graph traversal as strictly superior for social-network-shaped problems. Folded as an "Interview Caution" section onto [[graph-database|Graph Database]] and an "Interview Default" section onto [[NoSQL]].

## New Ground: Three-Factor Schema Design Driver

Data volume, access patterns, and consistency requirements — named as the three things every schema technique (keys, normalization, indexing, sharding) ultimately serves. This is a genuinely new organizing framework, not previously stated anywhere in the wiki; it's the core of the new [[data-modeling|Data Modeling]] page.

## New Ground: Dropping Foreign Keys at Scale

Not previously on [[foreign-key|Foreign Key]]: at very large scale, some systems drop FK constraints and enforce referential integrity at the application layer instead, trading a database-level guarantee for write throughput. Folded in as a "Cost at Scale" section.

## New Ground: Interview Checklist

A concrete 6-step sequence for introducing a schema in a high-level design (database type → columns per entity → keys → indexes → denormalization decision → sharding decision). Captured in [[data-modeling|Data Modeling]]'s Interview Checklist section.

## Related Pages

- [[data-modeling|Data Modeling]]
- [[relational-model|Relational Model]]
- [[NoSQL]]
- [[graph-database|Graph Database]]
- [[document-database|Document Database]]
- [[key-value-store|Key-Value Store]]
- [[wide-column-store|Wide-Column Store]]
- [[foreign-key|Foreign Key]]
- [[primary-key|Primary Key]]
- [[database-index|Database Index]]
- [[data-denormalization|Data Denormalization]]
- [[database-sharding|Database Sharding]]
- [[hellointerview-api-design|API Design for System Design Interviews]]
- [[hellointerview-caching|Caching for System Design Interviews]]
- [[hellointerview-sharding|Sharding in System Design Interviews]]
- [[hello-interview|Hello Interview]]
