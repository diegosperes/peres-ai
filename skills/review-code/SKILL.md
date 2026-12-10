---
name: review-code
description: Use for evidence-based code review, or for the design-patterns perspective on a Forge plan or design.
---

# Review Code

For code review, invoke this skill to lead the review and dispatch the four
specialist Review subagents below. This is the dispatcher, not a specialist
reviewer. The materials below are
supporting files, not separately discoverable skills. Read only the materials
needed for the route and pass their relevant instructions explicitly; do not
assume a child inherits this skill's context.

## Choose the route

- For a Forge plan or design without code, use the separate design-patterns
  route below. Do not treat a plan as code.
- Otherwise, if no actual code, diff, or code revision is available, stop and
  ask for one. A description of intended behavior is not code.
- With actual code, a diff, or a code revision, use the four-reviewer route.
  Identify the exact review scope and supply the actual artifacts or precise
  readable locations and revisions to each reviewer.

## Four-reviewer route

Dispatch four independent `review` subagents in parallel, one per assignment:

| Assignment | Supporting material |
| --- | --- |
| principles | [principles/reference.md](principles/reference.md) |
| smells/refactoring | [smells-refactoring/reference.md](smells-refactoring/reference.md), with [catalog.md](smells-refactoring/catalog.md) when needed |
| test cases | [test-cases/reference.md](test-cases/reference.md), with its applicable preference as resolved below |
| style | [style/reference.md](style/reference.md), with its applicable preference as resolved below |

Each dispatch must explicitly identify it as a **specialist worker**, its one
assignment, relevant supporting material and preference state, the request,
code scope and revision, review criteria, evidence and limitations. Require
specific location, evidence, consequence, proportionate correction, impact
and confidence for each finding; require missing evidence and unverified
claims to be reported. Workers must not modify artifacts or files, dispatch subagents,
invoke `review-code`, switch assignments, or synthesize the other workers.
They follow the Review agent's impact and confidence policy, but do not issue
the final review verdict. The dispatcher collects all four results,
deduplicates underlying issues, and produces one synthesized review under the
applicable Review policy, including limitations and exactly one verdict when
the Review contract requires it.

Use an actually available dispatch interface that can launch four independent
`review` workers in parallel and enforce their read-only scope. Do not
substitute sequential work, the dispatcher itself, another agent, or four
labels on one review. If the interface, permissions, independent parallel
dispatch, relevant material access, or a required worker is unavailable or
cannot be used safely, stop and report the limitation; do not claim the
four-reviewer review completed. Never recursively dispatch from a worker.

## Preference resolution

For each of style and test cases, consider its legacy installed
`review-code-<specialist>/personal-preference.md` and its new installed
`review-code/<specialist>/personal-preference.md`. Inspect applicable
discovery/configuration locations without exposing preference contents in a
conflict report. An ambiguous location, inaccessible file, or uncertain
effective read is not proof that a file is absent or in use.

- **Old only:** preserve it. Do not copy it without specific authorization or
  overwrite anything. Migration is incomplete until the effective read is
  verified in a separately authorized migration; do not claim it was used.
- **New only:** preserve and use the new file when its effective read is
  established; verify that read during separately authorized migration.
- **Both identical:** preserve both and use the new file when its effective
  read is established; obtain consent before retiring the old one.
- **Both different:** preserve both, report the conflict without their
  contents, and require the user's decision. Block the affected route until
  the conflict is resolved and the effective read verified.
- **Neither:** do not fabricate preferences or claim a preference was read;
  report the limitation and follow the specialist's no-preference guidance.

When a preference exists but its effective read cannot be established, block
the affected route and report the limitation rather than claiming it was used
or silently disregarding it. Do not silently fall
back to repository defaults over an installed customization. Before any live
migration, inventory entries and customizations, obtain specific authorization,
preserve recoverable copies outside discovery, and verify before retiring
anything; if safe preservation or verification is impossible, report migration
incomplete. This skill does not itself authorize live changes.

## Forge plan or design route

For a Forge plan or design without code, read
[design-patterns/reference.md](design-patterns/reference.md) for the
`review-code-design-patterns` perspective. Apply it to the supplied plan or
design without launching the four code reviewers or inventing code. Retain
Forge's independent review, exact-plan approval, publication gates, and
Review's single synthesized verdict. If the design material cannot be read,
report the limitation rather than claiming the perspective was applied.
