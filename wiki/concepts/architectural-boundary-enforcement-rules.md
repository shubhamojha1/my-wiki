---
title: "Architectural Boundary Enforcement Rules"
type: concept
tags: [ai-agents, architecture, verification, harness-engineering]
created: 2026-07-08
sources: ["https://walkinglabs.github.io/learn-harness-engineering/en/lectures/lecture-10-why-end-to-end-testing-changes-results/"]
---

# Architectural Boundary Enforcement Rules

Architectural boundary enforcement rules convert an architecture document into an executable check, rather than leaving a boundary as prose a developer or agent could silently violate. [[harness-engineering-lecture-10-only-full-pipeline-run-counts|Lecture 10. Only a Full Pipeline Run Counts as Real Verification]] gives a concrete example: checking that a renderer process never directly calls a Node.js API, via a grep pattern that fails the build if a violation exists.

This applies the same logic as [[harness-primitive|Harness Primitive]] (Lecture 08's "documents are for humans to read; primitives are for systems to execute") specifically to architecture rules: a boundary that's only documented can decay unnoticed, but a boundary enforced by a failing build cannot.

Boundaries need to be established before implementation begins, per [[harness-engineering-lecture-10-only-full-pipeline-run-counts|Lecture 10]]'s citation of OpenAI's experience: agents copy whatever pattern already exists in a repository, so a weak or absent boundary at day one propagates. See [[layered-domain-architecture|Layered Domain Architecture]] for OpenAI's own concrete example of such a boundary. The guiding principle is the same one from Lecture 02: enforce invariants, don't micromanage implementation.

## Related

- [[layered-domain-architecture|Layered Domain Architecture]]
- [[harness-primitive|Harness Primitive]]
- [[three-layer-termination-validation|Three-Layer Termination Validation]]
- [[harness-engineering|Harness Engineering]]
