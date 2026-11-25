---
title: "Codex"
type: entity
tags: [ai-agents, openai, coding-assistant]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-02-what-a-harness-actually-is/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-10-why-end-to-end-testing-changes-results/"]
---

# Codex

Codex is OpenAI's coding agent used in the lecture series as the reference point for harness engineering.

[[harness-engineering-lecture-01-strong-models-dont-mean-reliable-execution|Lecture 01]] points to OpenAI's million-line repo experiment: the important change was not the model itself, but the harness around it. Better task decomposition, explicit repo conventions, and stronger verification loops made Codex much more reliable on long-running engineering work.

[[harness-engineering-lecture-02-what-a-harness-actually-is|Lecture 02]] adds architectural detail: Codex uses git worktrees for environment isolation and has local observability (logs, metrics, traces). It performs significantly better in repositories with structured documentation like `AGENTS.md` and clear verification commands — i.e. it rewards a strong [[harness-engineering|Instruction and Feedback Subsystem]].

[[harness-engineering-lecture-10-only-full-pipeline-run-counts|Lecture 10]] cites Codex's own practices again: error messages written for agents must include fix instructions (not just state that something failed), and OpenAI's [[layered-domain-architecture|Layered Domain Architecture]] pattern establishes strict layering before implementation starts specifically because agents copy existing repository patterns.

## Related

- [[OpenAI]]
- [[harness-engineering|Harness Engineering]]
- [[agent-state-management|Agent State Management]]
- [[Cursor]]
- [[layered-domain-architecture|Layered Domain Architecture]]
- [[harness-engineering-lecture-01-strong-models-dont-mean-reliable-execution|Lecture 01. Strong Models Don't Mean Reliable Execution]]
- [[harness-engineering-lecture-02-what-a-harness-actually-is|Lecture 02. What a Harness Actually Is]]
- [[harness-engineering-lecture-10-only-full-pipeline-run-counts|Lecture 10. Only a Full Pipeline Run Counts as Real Verification]]
