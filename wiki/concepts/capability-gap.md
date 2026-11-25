---
title: "Capability Gap"
type: concept
tags: [ai-agents, evaluation, machine-learning]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-02-what-a-harness-actually-is/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-03-why-the-repository-must-become-the-system-of-record/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-04-why-one-giant-instruction-file-fails/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-05-why-long-running-tasks-lose-continuity/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-06-why-initialization-needs-its-own-phase/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-07-why-agents-overreach-and-under-finish/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-08-why-feature-lists-are-harness-primitives/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-09-why-agents-declare-victory-too-early/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-10-why-end-to-end-testing-changes-results/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-11-why-observability-belongs-inside-the-harness/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-12-why-every-session-must-leave-a-clean-state/"]
---

# Capability Gap

The capability gap is the difference between what a model can do on benchmarks and what it can do on real engineering tasks.

Lecture 01 uses SWE-bench Verified pass rates as an example. A score in the 50-60 percent range may look acceptable on paper, but it still means a large share of tasks are not solved. Real projects are harder because requirements are vague, conventions are implicit, and verification is often missing.

[[harness-engineering-lecture-02-what-a-harness-actually-is|Lecture 02]] adds a second, more granular data point: a ~20,000-line TypeScript + React project ran the *same model* through four stages of harness improvement — basic README (20% success) → `AGENTS.md` with conventions (60%) → explicit verification commands (80%) → progress-file templates (80-100%). The entire gap closed through harness changes alone, with zero change to the model. See [[harness-engineering|Harness Engineering]] and [[controlled-variable-exclusion-test|Controlled Variable Exclusion Test]] for how to isolate which subsystem is responsible for a given gap.

[[harness-engineering-lecture-03-repository-as-system-of-record|Lecture 03]] adds a third data point: a 30-microservice e-commerce platform reduced agent task failure from 70% to much lower purely by centralizing scattered architectural knowledge into standardized repo documentation (`AGENTS.md`/`ARCHITECTURE.md`/`CONSTRAINTS.md`/`PROGRESS.md`) — closing the [[knowledge-visibility-gap|Knowledge Visibility Gap]] rather than changing the model.

[[harness-engineering-lecture-04-split-instructions-across-files|Lecture 04]] adds a fourth: a SaaS team split a bloated 600-line instruction file into an 80-line [[entry-file|Entry File]] plus topic documents. Task success rose from 45% to 72%, and — notably the first security-specific metric in this series — security-constraint compliance rose from 60% to 95%, purely from fixing [[instruction-bloat|Instruction Bloat]] and the [[lost-in-the-middle|Lost in the Middle]] effect.

[[harness-engineering-lecture-05-keeping-context-alive-across-sessions|Lecture 05]] adds a fifth: structured state persistence (`PROGRESS.md` + [[decision-log|Decision Log]] + verification records) versus a baseline lacking these mechanisms cut rebuild time by 78%, raised feature completion from 58% to 100%, and cut defect rate from 43% to 8%.

[[harness-engineering-lecture-06-initialize-before-every-work-session|Lecture 06]] adds a sixth, citing Anthropic's long-running application development research directly: projects using a dedicated [[initialization-phase|Initialization Phase]] showed 31% higher feature completion rates in multi-session scenarios than projects that mixed setup and implementation.

[[harness-engineering-lecture-07-draw-clear-task-boundaries|Lecture 07]] adds a seventh, and the first to compare two *policies* on the same project rather than a before/after harness addition: a REST API project run unconstrained (5 simultaneous features) hit only 37.5% final completion despite ~800 lines written, versus 87.5% final completion with a [[wip-limit|WIP=1]] policy and ~1200 lines written sequentially. See [[overreach-and-under-finish|Overreach and Under-finish]].

[[harness-engineering-lecture-08-feature-lists-as-harness-primitives|Lecture 08]] adds an eighth: unstructured task tracking produced 20-minute diagnostic periods per new session and duplicate implementations of already-built functionality; a structured [[scope-surface|feature list]] cut resume time to 3 minutes with zero rework, and delivered 45% higher feature completion than free-form tracking.

[[harness-engineering-lecture-09-preventing-premature-victory-declarations|Lecture 09]] adds a ninth: a password-reset feature passed all its unit tests and was declared complete, but the end-to-end flow was never run, the DB migration left the schema inconsistent, and email config was missing. Enforcing [[three-layer-termination-validation|Three-Layer Termination Validation]] caught all three defects within the session, saving an estimated 5-10x the cost of a post-hoc fix.

[[harness-engineering-lecture-10-only-full-pipeline-run-counts|Lecture 10]] adds a tenth, and the sharpest ratio yet: an Electron file-export feature with five component-boundary defects. Unit tests caught zero of five. End-to-end tests caught all five. Test time rose from 2 seconds to 15 — an acceptable cost for catching every defect that would otherwise have shipped.

[[harness-engineering-lecture-11-making-runtime-observable|Lecture 11]] adds an eleventh: Anthropic's three-agent (planner/generator/evaluator) build of a browser-based DAW, a distinct experiment from Lecture 01/09's game-editor case study, spent 3 hours 50 minutes and $124.70 across three build/QA rounds, with evaluator reliability itself improving over the rounds once its rubric was refined against cases where it diverged from human judgment. A smaller supporting example (dark-mode implementation) showed a 3x efficiency gain from a sprint contract and rubric alone, observability as the single variable.

[[harness-engineering-lecture-12-leave-a-clean-handoff|Lecture 12]] adds a twelfth, and the first *longitudinal* data point in this series (12 weeks rather than a single before/after): an Electron project without an enforced clean-state check degraded from 100% build/test pass and a 5-minute startup in week 1 to 68%/61%/60+ minutes by week 12, versus 97%/95%/9 minutes with the check enforced — a cleanup cost of roughly 5 extra minutes per session that saved dozens of hours over the full period.

## Related

- [[SWE-bench]]
- [[harness-engineering|Harness Engineering]]
- [[verification-gap|Verification Gap]]
- [[harness-induced-failure|Harness-Induced Failure]]
- [[controlled-variable-exclusion-test|Controlled Variable Exclusion Test]]
- [[knowledge-visibility-gap|Knowledge Visibility Gap]]
- [[instruction-bloat|Instruction Bloat]]
- [[decision-log|Decision Log]]
- [[initialization-phase|Initialization Phase]]
- [[overreach-and-under-finish|Overreach and Under-finish]]
- [[scope-surface|Scope Surface]]
- [[three-layer-termination-validation|Three-Layer Termination Validation]]
- [[architectural-boundary-enforcement-rules|Architectural Boundary Enforcement Rules]]
- [[layered-observability|Layered Observability]]
- [[evaluator-rubric|Evaluator Rubric]]
- [[cleanup-loop|Cleanup Loop]]
