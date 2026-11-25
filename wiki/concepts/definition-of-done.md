---
title: "Definition of Done"
type: concept
tags: [ai-agents, testing, project-management]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-02-what-a-harness-actually-is/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-07-why-agents-overreach-and-under-finish/"]
---

# Definition of Done

A definition of done is a set of explicit acceptance criteria that can be checked by command or inspection.

In Lecture 01, a good definition of done includes the intended endpoint, behavior requirements, and the exact tests or checks that prove completion. Without that, the agent invents its own stopping rule.

[[harness-engineering-lecture-02-what-a-harness-actually-is|Lecture 02]] operationalizes this as the [[harness-engineering|Feedback Subsystem]]: list the actual verification commands in the repo's instruction file, e.g.

```
Verification commands:
- Tests: pytest tests/ -x
- Type check: mypy src/ --strict
- Lint: ruff check src/
- Full verification: make check (includes all above)
```

The lecture calls this subsystem typically the highest-ROI harness investment — cheap to write, and it directly closes the [[verification-gap|Verification Gap]].

[[harness-engineering-lecture-07-draw-clear-task-boundaries|Lecture 07]] pushes this down a level of granularity, from "the feature is done" to "this specific atomic task is done" — see [[completion-evidence|Completion Evidence]]. Per-task completion evidence is what makes a [[wip-limit|WIP Limit]] enforceable rather than aspirational.

## Related

- [[harness-engineering|Harness Engineering]]
- [[verification-gap|Verification Gap]]
- [[diagnostic-loop|Diagnostic Loop]]
- [[completion-evidence|Completion Evidence]]
