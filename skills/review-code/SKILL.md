---
name: review-code
description: Use when reviewing code or a code revision for quality and correctness.
---

# Review Code

Dispatch four independent `review` agents in parallel, each reviewing the same
code scope using its assigned material:

- Principles: [reference](principle/reference.md)
- Smells/refactoring: [reference](smells-refactoring/reference.md) and [catalog](smells-refactoring/catalog.md)
- Style: [reference](style/reference.md)
- Test cases: [reference](test-cases/reference.md)

Give each specialist worker the request, exact artifacts and revision, criteria,
evidence, relevant guidance and source-labeled decisions; ask for evidence-backed
findings and limitations. Workers must not dispatch subagents, invoke
`review-code`, or synthesize findings.

If parallel dispatch or a required worker is unavailable, stop and report the
review incomplete. Otherwise, synthesize and deduplicate findings under the
Review contract.

## Shared guidance and resolution

Use [shared general guidance](general-preferences.md) and each specialist's
matching `general-preferences.md`.
