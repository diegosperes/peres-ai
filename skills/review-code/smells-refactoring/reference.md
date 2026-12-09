---
name: review-code-smells-refactoring
description: Use when reviewing code for code smells, maintainability problems, or refactoring opportunities.
---

# Review Code Smells and Refactoring

## Core principle

A smell is a hypothesis to investigate, not a verdict. Name one only when you can point to concrete evidence and a consequence that matters: a change that is harder than it needs to be, a failure mode, or a maintenance cost. Prefer the smallest behavior-preserving change that resolves the underlying problem. [catalog.md](catalog.md) is a lookup aid for names and techniques, not a checklist of required fixes.

## When to use

Use when reviewing code for maintainability problems, or when proposing or evaluating refactoring improvements. Pair with the [principles material](../principles/reference.md) for design judgment and [design-patterns material](../design-patterns/reference.md) for collaboration and alternative-design questions; this material supplies smell names and techniques and does not replace them. Do not use it to justify behavior changes, rewrites, or abstraction for its own sake.

## Workflow

1. **Establish context.** Identify what the code is for, its callers, and the observable behavior that must be preserved. Note missing tests or characterization coverage that would make a change risky to verify.
2. **Identify candidates from symptoms.** Point to concrete code symptoms—repeated fragments, a method that reads many fields of another object, a value threaded through many call sites—rather than to style preference.
3. **Look up the candidate** in [catalog.md](catalog.md). Use its categories only as navigation; a name summarizes a signal, it does not prove a problem.
4. **Select techniques** from the catalog. For each, state why it fits this context, its trade-offs, and what it would change.
5. **Adapt to the project's idioms.** Do not transplant machinery—hierarchies, wrappers, extra indirection—that the problem or codebase does not justify. Say when a technique does not translate to the project's language and idioms.
6. **Check behavior preservation.** Confirm the change keeps evaluation order, error and failure semantics, resource handling, concurrency, and other observable behavior; state how to verify it through tests, characterization, or targeted manual checks.
7. **Deduplicate.** Report one finding per underlying problem. Do not restate the same issue under a principle label, a design-partner label, and a smell label.

## Reporting each finding

For every finding, include:

- **Location and evidence:** the artifact and specific location, with the observed code or behavior.
- **Smell:** the named smell, or "no established smell" when none fits.
- **Consequence:** the concrete effect—what becomes harder, riskier, or more likely to fail.
- **Recommendation:** a technique from the catalog, or "no change advised" with the reason.
- **Behavior-preservation risk:** what could change observably and why it matters.
- **Verification:** what must be run or checked before the change is trusted.

Assign confidence and impact using the Review agent's existing policy: confidence bands, impact-first ordering, and the rule that only sufficiently confident findings justify revision. State confidence explicitly and never present an estimate as measured fact.

## Failure and uncertainty handling

- If [catalog.md](catalog.md) does not cover the situation, say so. Do not invent a smell name, technique, or source claim.
- Do not present a catalog summary or its source attribution as verified fact beyond what catalog.md records.
- If a refactoring would change observable behavior, call it out and recommend against presenting it as a refactor.
- If a proposed change adds complexity the evidence does not justify, recommend against it and describe the smaller alternative.

## Do not

- Flag length, use of a pattern, or naming on its own; connect every finding to a consequence.
- Demand an abstraction, hierarchy, or indirection without demonstrated need.
- Recommend behavior-changing "refactors", or bundle unrelated cleanups into one finding.
- Duplicate the same issue across the three review skills.
- Claim a check, test, or verification ran when it did not.
