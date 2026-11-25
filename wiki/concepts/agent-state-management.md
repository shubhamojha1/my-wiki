---
title: "Agent State Management"
type: concept
tags: [ai-agents, state-management, software-engineering]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-03-why-the-repository-must-become-the-system-of-record/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-05-why-long-running-tasks-lose-continuity/"]
---

# Agent State Management

Agent state management is the part of harness engineering that preserves useful work across sessions.

Lecture 01 treats the repository as the system of record. Notes, architectural decisions, and partially completed work should live somewhere persistent so a fresh session does not have to rediscover the same facts from scratch.

[[harness-engineering-lecture-03-repository-as-system-of-record|Lecture 03]] gives this a concrete structure: a `PROGRESS.md` tracking completed work, in-progress items, and blockers as part of the [[system-of-record|System of Record]], plus [[agent-state-acid-principles|Agent State ACID Principles]] as a checklist for whether that state is actually durable, isolated, consistent, and atomically updated.

[[harness-engineering-lecture-05-keeping-context-alive-across-sessions|Lecture 05]] adds the piece Lecture 03 didn't cover: preserving *why* a decision was made, not just what state things are in. `PROGRESS.md` tracks the "what"; a [[decision-log|Decision Log]] (`DECISIONS.md`) tracks the "why," which plain compaction tends to lose. It also names the cost of getting this wrong — [[rebuild-cost|Rebuild Cost]] (time to reach executable state in a new session) and [[Drift]] (growing agent/repo mismatch across sessions) — and the fix: an explicit [[harness-initialization-flow|Harness Initialization Flow]] (clock-in/clock-out routines) plus a deliberate choice between [[compaction-vs-reset|Compaction vs. Reset]] for continuing work when context runs low.

## Related

- [[harness-engineering|Harness Engineering]]
- [[diagnostic-loop|Diagnostic Loop]]
- [[context-anxiety|Context Anxiety]]
- [[Codex]]
- [[system-of-record|System of Record]]
- [[agent-state-acid-principles|Agent State ACID Principles]]
- [[decision-log|Decision Log]]
- [[rebuild-cost|Rebuild Cost]]
- [[Drift]]
- [[harness-initialization-flow|Harness Initialization Flow]]
- [[compaction-vs-reset|Compaction vs. Reset]]
