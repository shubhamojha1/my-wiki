---
title: "Verification Gap"
type: concept
tags: [ai-agents, testing, software-engineering]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-09-why-agents-declare-victory-too-early/"]
---

# Verification Gap

The verification gap is the distance between the agent's confidence that a task is done and the task actually being correct.

Lecture 01 treats this as one of the most common failure modes. Agents can write plausible code, inspect it briefly, and then stop without running the checks that would show the work is incomplete.

[[harness-engineering-lecture-09-preventing-premature-victory-declarations|Lecture 09]] names the moment this gap produces a concrete failure: a [[premature-completion-declaration|Premature Completion Declaration]]. It also grounds the gap in real research rather than treating it as an anecdotal quirk — Guo et al.'s 2017 finding that neural networks are systematically overconfident, sharpened by Anthropic's 2026 result that self-evaluation specifically inflates further (see [[confidence-calibration-bias|Confidence Calibration Bias]]) — and gives a structural fix, [[three-layer-termination-validation|Three-Layer Termination Validation]], rather than leaving verification as a vague aspiration.

## Related

- [[definition-of-done|Definition of Done]]
- [[harness-engineering|Harness Engineering]]
- [[diagnostic-loop|Diagnostic Loop]]
- [[context-anxiety|Context Anxiety]]
- [[premature-completion-declaration|Premature Completion Declaration]]
- [[confidence-calibration-bias|Confidence Calibration Bias]]
- [[three-layer-termination-validation|Three-Layer Termination Validation]]
