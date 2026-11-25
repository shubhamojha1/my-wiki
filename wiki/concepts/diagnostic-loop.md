---
title: "Diagnostic Loop"
type: concept
tags: [ai-agents, debugging, software-engineering]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/"]
---

# Diagnostic Loop

The diagnostic loop is the repeatable process of executing a task, observing the failure, attributing it to a specific harness layer, fixing that layer, and running again.

The lecture recommends treating each failure as a signal. If the same model keeps failing in the same way, the next move is to repair the harness, not to blame the model in the abstract.

## Related

- [[harness-engineering|Harness Engineering]]
- [[harness-induced-failure|Harness-Induced Failure]]
- [[agent-state-management|Agent State Management]]
- [[definition-of-done|Definition of Done]]
