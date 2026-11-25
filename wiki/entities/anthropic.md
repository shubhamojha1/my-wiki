---
title: "Anthropic"
type: entity
tags: [organization, ai-research, machine-learning]
created: 2026-07-07
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-01-why-capable-agents-still-fail/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-06-why-initialization-needs-its-own-phase/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-07-why-agents-overreach-and-under-finish/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-09-why-agents-declare-victory-too-early/", "https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-11-why-observability-belongs-inside-the-harness/"]
---

# Anthropic

Anthropic is an AI company whose models and research are cited repeatedly across the [[learn-harness-engineering|Learn Harness Engineering]] series as evidence that harness quality can dominate agent performance.

Lecture 01 cites a controlled experiment where the same model and prompt were run twice. The weak setup failed quickly. The stronger setup added planner, generator, and evaluator roles and produced a working result.

[[harness-engineering-lecture-06-initialize-before-every-work-session|Lecture 06]] cites Anthropic's long-running application development research directly: projects using a dedicated [[initialization-phase|Initialization Phase]] showed 31% higher feature completion rates in multi-session scenarios than projects mixing setup and implementation.

[[harness-engineering-lecture-07-draw-clear-task-boundaries|Lecture 07]] cites Anthropic again: agents using a "small next step" strategy show a 37% higher task completion rate than agents given broad prompts — the research basis for [[wip-limit|WIP=1]]. See [[overreach-and-under-finish|Overreach and Under-finish]].

[[harness-engineering-lecture-09-preventing-premature-victory-declarations|Lecture 09]] revisits Lecture 01's planner/generator/evaluator experiment with concrete figures for the first time: a bare single agent took 20 minutes and $9 (core features not working); three agents took 6 hours and $200 (core features working). It also cites Anthropic's 2026 research on self-evaluation bias — agents grading their own work give systematically inflated assessments — as the basis for [[worker-checker-separation|Worker/Checker Separation]]. See [[confidence-calibration-bias|Confidence Calibration Bias]].

[[harness-engineering-lecture-11-making-runtime-observable|Lecture 11]] documents a **separate, distinct** Anthropic experiment (March 2026, not the same one as above): a three-agent (planner/generator/evaluator) build of a browser-based DAW using the Web Audio API. Total cost across three build/QA rounds: 3 hours 50 minutes, $124.70. Anthropic is also cited here for the observation that incomplete work handed to a new session costs 30-50% of that session's time on redundant re-diagnosis — see [[layered-observability|Layered Observability]] and [[sprint-contract|Sprint Contract]].

## Related

- [[claude-sonnet|Claude Sonnet]]
- [[harness-induced-failure|Harness-Induced Failure]]
- [[harness-engineering|Harness Engineering]]
- [[initialization-phase|Initialization Phase]]
- [[overreach-and-under-finish|Overreach and Under-finish]]
- [[worker-checker-separation|Worker/Checker Separation]]
- [[confidence-calibration-bias|Confidence Calibration Bias]]
- [[layered-observability|Layered Observability]]
- [[sprint-contract|Sprint Contract]]
- [[evaluator-rubric|Evaluator Rubric]]
- [[harness-engineering-lecture-01-strong-models-dont-mean-reliable-execution|Lecture 01. Strong Models Don't Mean Reliable Execution]]
- [[harness-engineering-lecture-06-initialize-before-every-work-session|Lecture 06. Make the Agent Initialize Before Every Work Session]]
- [[harness-engineering-lecture-07-draw-clear-task-boundaries|Lecture 07. Draw Clear Task Boundaries for Agents]]
- [[harness-engineering-lecture-09-preventing-premature-victory-declarations|Lecture 09. Preventing Agents from Declaring Victory Too Early]]
- [[harness-engineering-lecture-11-making-runtime-observable|Lecture 11. Making the Agent's Runtime Observable]]
