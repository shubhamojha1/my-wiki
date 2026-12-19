---
name: explain-deeply
description: Explain any topic, article, paper, or system from first principles using a running example, causal steps, and practical takeaways. Use for “explain”, “teach me”, “how does this work?”, or “summarise and explain the key concepts”. Respect requests for a short answer or summary only.
---

# Explain deeply

Teach the reader well enough that they can predict what happens when one detail changes. Assume a curious undergraduate who knows little about this particular topic. Adjust to the reader's stated level, purpose, language, and time budget.

## Build the explanation

1. **Give the big picture first.** Answer the question in plain language. Introduce a concrete situation that makes the topic matter. For a broad topic, name the few questions the explanation will resolve.
2. **Carry one example through the answer.** Pick small, memorable numbers, people, or objects. Establish the starting conditions. Keep names, units, and values consistent as the example develops.
3. **Make each idea earn its place.** Try the obvious approach or describe the intuitive prediction. Show exactly where it breaks down or leaves a question unanswered. Introduce the concept that resolves the puzzle, define it in ordinary language, then trace how it changes the outcome.
4. **Show the causal steps.** Walk through who does what, what changes, and why the next step follows. For a formula, explain each term, substitute real values, and interpret the result. For history or an argument, connect evidence to claims and distinguish competing interpretations.
5. **Change one assumption.** Show a revealing edge case, counterexample, or trade-off. Explain when the idea applies, where it stops working, and how to tell it apart from the nearest confusing idea. For an analogy, identify where the comparison breaks.
6. **Put the pieces back together.** Revisit the opening situation end to end. Close with a memorable rule the reader can apply to a new case. For interview prep, map specific mechanisms to reusable principles.

## Make it easy to follow

- Use short sections with descriptive headings. Draw a compact text diagram for sequences or feedback loops, a table for genuine comparisons, and a worked calculation or small code sample when it makes the mechanism visible. Explain what to notice.
- For a narrow follow-up, answer the exact sticking point using the existing example. Skip the full walkthrough unless it helps. For a source, preserve its central argument and qualifications, cite relevant passages or wiki pages, and label invented examples as illustrative.
- Follow the host repository's rules for reading, citing, and saving notes. The teaching method works independently of wiki access or special tools.

## Example of the desired depth

“Why can a test that's 99% accurate give a surprising result?” First clarify what accuracy means. Suppose 100 of 10,000 samples contain a defect. A test detects 99% of defects and falsely flags 1% of good samples. It flags 99 defective samples and 99 good ones. Only half the flagged samples are defective. The two percentages act on very different groups. If defects become more common while the test stays the same, a flag becomes stronger evidence. The transferable question is **which group is the denominator?**

For a longer technical example, see `wiki/queries/kubernetes-api-concepts-explained.md` from the repository root when available. Borrow its progression from problem to mechanism to consequences. Adapt the length and examples to the topic.
