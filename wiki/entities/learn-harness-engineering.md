---
title: "Learn Harness Engineering"
type: entity
tags: [ai-agents, education, software-engineering]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-02-what-a-harness-actually-is/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-03-why-the-repository-must-become-the-system-of-record/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-04-why-one-giant-instruction-file-fails/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-05-why-long-running-tasks-lose-continuity/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-06-why-initialization-needs-its-own-phase/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-07-why-agents-overreach-and-under-finish/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-08-why-feature-lists-are-harness-primitives/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-09-why-agents-declare-victory-too-early/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-10-why-end-to-end-testing-changes-results/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-11-why-observability-belongs-inside-the-harness/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-12-why-every-session-must-leave-a-clean-state/"]
---

# Learn Harness Engineering

`Learn Harness Engineering` is a lecture series about making coding agents reliable through better task framing, repository conventions, validation, and state management.

Lecture 01 argues that model capability is only one input to success — the harness around the model determines whether the agent can understand the task, execute it cleanly, and prove that it is finished. Lecture 02 follows up with a precise structural definition: a harness is exactly five subsystems (instruction, tool, environment, state, feedback), and a project can be audited against that model directly. Lecture 03 sharpens the Instruction and State subsystems further, arguing the repo must be an authoritative [[system-of-record|System of Record]], not just code storage, and giving concrete tools ([[fresh-session-test|Fresh Session Test]], [[agent-state-acid-principles|Agent State ACID Principles]]) to check that it actually is. Lecture 04 zooms into the Instruction Subsystem specifically: why instruction files balloon over time ([[instruction-bloat|Instruction Bloat]]), why that's actively harmful rather than just wasteful ([[lost-in-the-middle|Lost in the Middle]]), and how to split one giant file into an [[entry-file|Entry File]] plus topic documents. Lecture 05 zooms into the State Subsystem: why bigger context windows can't fix cross-session continuity loss, why compaction preserves the "what" of a decision but drops the "why" ([[decision-log|Decision Log]]), and what an explicit [[harness-initialization-flow|Harness Initialization Flow]] looks like. Lecture 06 argues initialization deserves its own dedicated phase entirely separate from implementation ([[initialization-phase|Initialization Phase]]) — distinct from Lecture 05's per-session clock-in/clock-out routine — because mixing setup and feature work weakens both. Lecture 07 turns to task scoping within a session: why agents overreach and under-finish ([[overreach-and-under-finish|Overreach and Under-finish]]), and how a [[wip-limit|WIP Limit]] of one, backed by executable [[completion-evidence|Completion Evidence]] and an externalized [[scope-surface|Scope Surface]], fixes it. Lecture 08 sharpens that same scope surface into a precise state machine and names the broader principle behind it: a [[harness-primitive|Harness Primitive]] is a machine-enforced artifact, not a document a human merely reads. Lecture 09 turns to why agents declare victory too early ([[premature-completion-declaration|Premature Completion Declaration]]), grounding it in real research on [[confidence-calibration-bias|Confidence Calibration Bias]] and fixing it with [[three-layer-termination-validation|Three-Layer Termination Validation]] and [[worker-checker-separation|Worker/Checker Separation]]. Lecture 10 extends that same validation with a fourth blind-spot category (resource lifecycle issues) and argues end-to-end testing doesn't just catch more defects, it changes how the agent codes — backed by executable [[architectural-boundary-enforcement-rules|Architectural Boundary Enforcement Rules]] like OpenAI's [[layered-domain-architecture|Layered Domain Architecture]], and strengthened over time via [[review-feedback-promotion|Review Feedback Promotion]]. Lecture 11 deepens the Feedback Subsystem into [[layered-observability|Layered Observability]] — a runtime layer ([[task-trace|Task Trace]]) and a process layer ([[sprint-contract|Sprint Contract]], [[evaluator-rubric|Evaluator Rubric]]) — and supplies the missing reliability mechanism for [[worker-checker-separation|Worker/Checker Separation]]: an evaluator is only as good as the rubric it scores against. Lecture 12 closes the loop on session boundaries, giving Lecture 05's clock-out a concrete five-condition [[harness-initialization-flow|clean-state]] definition, citing Lehman's laws to argue entropy growth is the default absent active [[cleanup-loop|cleanup]], and — the first counter-trend in the series — arguing harnesses should periodically be simplified ([[harness-simplification|Harness Simplification]]) as model capability improves, not just accumulated.

## What It Covers

- [[harness-engineering|Harness Engineering]]
- [[capability-gap|Capability Gap]]
- [[verification-gap|Verification Gap]]
- [[diagnostic-loop|Diagnostic Loop]]
- [[definition-of-done|Definition of Done]]
- [[context-anxiety|Context Anxiety]]
- [[agent-state-management|Agent State Management]]
- [[controlled-variable-exclusion-test|Controlled Variable Exclusion Test]]
- [[knowledge-visibility-gap|Knowledge Visibility Gap]]
- [[system-of-record|System of Record]]
- [[fresh-session-test|Fresh Session Test]]
- [[agent-state-acid-principles|Agent State ACID Principles]]
- [[instruction-bloat|Instruction Bloat]]
- [[lost-in-the-middle|Lost in the Middle]]
- [[instruction-signal-to-noise-ratio|Instruction Signal-to-Noise Ratio]]
- [[entry-file|Entry File]]
- [[rebuild-cost|Rebuild Cost]]
- [[Drift]]
- [[compaction-vs-reset|Compaction vs. Reset]]
- [[decision-log|Decision Log]]
- [[harness-initialization-flow|Harness Initialization Flow]]
- [[initialization-phase|Initialization Phase]]
- [[startup-readiness-checklist|Startup Readiness Checklist]]
- [[overreach-and-under-finish|Overreach and Under-finish]]
- [[wip-limit|WIP Limit]]
- [[completion-evidence|Completion Evidence]]
- [[scope-surface|Scope Surface]]
- [[harness-primitive|Harness Primitive]]
- [[premature-completion-declaration|Premature Completion Declaration]]
- [[confidence-calibration-bias|Confidence Calibration Bias]]
- [[worker-checker-separation|Worker/Checker Separation]]
- [[three-layer-termination-validation|Three-Layer Termination Validation]]
- [[verification-validation-dual-gate|Verification-Validation Dual Gate]]
- [[completion-priority-constraint|Completion Priority Constraint]]
- [[architectural-boundary-enforcement-rules|Architectural Boundary Enforcement Rules]]
- [[review-feedback-promotion|Review Feedback Promotion]]
- [[layered-domain-architecture|Layered Domain Architecture]]
- [[layered-observability|Layered Observability]]
- [[task-trace|Task Trace]]
- [[sprint-contract|Sprint Contract]]
- [[evaluator-rubric|Evaluator Rubric]]
- [[quality-document|Quality Document]]
- [[cleanup-loop|Cleanup Loop]]
- [[harness-simplification|Harness Simplification]]

## Related

- [[walking-labs|Walking Labs]]
- [[harness-engineering-lecture-01-strong-models-dont-mean-reliable-execution|Lecture 01. Strong Models Don't Mean Reliable Execution]]
- [[harness-engineering-lecture-02-what-a-harness-actually-is|Lecture 02. What a Harness Actually Is]]
- [[harness-engineering-lecture-03-repository-as-system-of-record|Lecture 03. Making the Repository the Single Source of Truth]]
- [[harness-engineering-lecture-04-split-instructions-across-files|Lecture 04. Split Instructions Across Files]]
- [[harness-engineering-lecture-05-keeping-context-alive-across-sessions|Lecture 05. Keeping Context Alive Across Sessions]]
- [[harness-engineering-lecture-06-initialize-before-every-work-session|Lecture 06. Make the Agent Initialize Before Every Work Session]]
- [[harness-engineering-lecture-07-draw-clear-task-boundaries|Lecture 07. Draw Clear Task Boundaries for Agents]]
- [[harness-engineering-lecture-08-feature-lists-as-harness-primitives|Lecture 08. Use Feature Lists to Constrain What the Agent Does]]
- [[harness-engineering-lecture-09-preventing-premature-victory-declarations|Lecture 09. Preventing Agents from Declaring Victory Too Early]]
- [[harness-engineering-lecture-10-only-full-pipeline-run-counts|Lecture 10. Only a Full Pipeline Run Counts as Real Verification]]
- [[harness-engineering-lecture-11-making-runtime-observable|Lecture 11. Making the Agent's Runtime Observable]]
- [[harness-engineering-lecture-12-leave-a-clean-handoff|Lecture 12. Leave a Clean Handoff at the End of Every Session]]
