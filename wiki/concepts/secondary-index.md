---
title: "Secondary Index"
type: concept
tags: [database, index]
created: 2026-04-23
---

# Secondary Index

A **secondary index** is an index that is not the clustered index. It provides an alternate access path to data.

## Characteristics

- **Multiple per table**: Can have many secondary indexes
- **Contains pointers**: Leaf nodes store row IDs, not data
- **Unique or non-unique**: Can enforce uniqueness constraint
- **Covering index**: Can satisfy query without table access

## How It Works

1. Query uses secondary index
2. Index returns row pointers (RIDs)
3. Table/clustered index accessed to get actual data
4. **Covering**: If all needed columns in index, skip table access

## Trade-offs

- **Pros**: Fast alternate access paths, can index any columns
- **Cons**: Additional storage, maintenance overhead on writes

## Also Known As

- Non-clustered index
- Non-clustered or secondary index (AlgoMaster terminology)

## Related

- [[clustered-index|Clustered Index]] — The primary/index table order
- [[index-scan|Index Scan]] — Access method
- [[covering-index|Covering Index]] — Query answered from index alone
- [[database-index|Database Index]] — General concept