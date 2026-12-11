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
| test cases | [test-cases/reference.md](test-cases/reference.md) |
| style | [style/reference.md](style/reference.md) |

Resolve guidance once per review as described below, then supply each worker
the mandatory guidance, relevant project conventions, shared personal and
shared general guidance, and only that worker's matching specialist personal
and general guidance. Label each source
and its effective decisions, conflicts and limitations. Supply only content
relevant to that worker's assignment; do not expose unrelated personal content.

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

## Shared guidance and resolution

Resolve these sources once for the review, before dispatch or the design route:

1. **Mandatory central guidance:** this skill's route, evidence, worker-scope,
   conflict-reporting and synthesis requirements, including Review's applicable
   impact, confidence and verdict policy, and the binding safety and evidence
   safeguards in the applicable specialist references. In particular, recommend
   test deletion or consolidation only when evidence supports retaining required
   distinct coverage; if significance is unknown, seek evidence or suggest
   characterization rather than claiming removal is safe. These safeguards
   override conflicting preferences and conventions; contextual suggestions in
   specialist references remain nonmandatory.
2. **Specialist personal guidance:** the matching optional file under
   `~/.config/opencode/review-code/specialists/`: `style.md`,
   `test-cases.md`, `principles.md`, `smells-refactoring.md`, or
   `design-patterns.md`, respectively.
3. **Shared personal guidance:** optional
   `~/.config/opencode/review-code/shared.md`.
4. **Project conventions:** relevant evidenced project instructions, formatter
   and linter configuration, and conventions in the reviewed code.
5. **Specialist general guidance:** the matching bundled file:
   [principles](principles/general-preferences.md),
   [smells/refactoring](smells-refactoring/general-preferences.md),
   [test cases](test-cases/general-preferences.md),
   [style](style/general-preferences.md), or
   [design patterns](design-patterns/general-preferences.md).
6. **Shared general guidance:** [general-preferences.md](general-preferences.md).
   General guidance is contextual, not personal preference or a universal
   requirement.

For conflicts, precedence is mandatory central > matching specialist personal >
shared personal > evidenced project conventions > matching specialist general >
shared general. Merge all nonconflicting applicable rules from every tier,
preserving source identity; resolve conflicting rules at their highest priority.
Personal guidance takes precedence over general guidance, with matching
specialist guidance ahead of shared guidance within each layer.
Report relevant conflicting sources and the effective decision in the
synthesized review, without disclosing personal preference contents. If
equal-priority labeled migrated content conflicts, ignore the conflicting
rules and report their sources and the unresolved decision; do not pick a
winner. Apply nonconflicting rules normally.

Missing optional personal files are normal: do not invent preferences or report
their absence as an error. Read the relevant bundled general files; if a
bundled file is missing or any applicable source is unreadable or its meaning
or applicability is ambiguous, report the limitation, ignore its unresolved
rules, and continue with resolvable guidance. Do not claim an unreadable source
was used. The synthesized review must flag missing context and any unresolved
guidance that limits confidence. Do not mutate or migrate personal files as
part of review.

## Forge plan or design route

For a Forge plan or design without code, read
[design-patterns/reference.md](design-patterns/reference.md) for the
`review-code-design-patterns` perspective. Resolve mandatory guidance, relevant
project conventions, shared personal, matching `specialists/design-patterns.md`
personal, [shared general](general-preferences.md) and matching
[design-patterns general](design-patterns/general-preferences.md) sources
once and supply their relevant source-labeled effective decisions and limitations to
the applicable reviewer; do not send other specialists' personal guidance.
Apply the perspective to the supplied plan or
design without launching the four code reviewers or inventing code. Retain
Forge's independent review, exact-plan approval, publication gates, and
Review's single synthesized verdict. If the design material cannot be read,
report the limitation rather than claiming the perspective was applied.
