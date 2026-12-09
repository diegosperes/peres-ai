---
name: review-code-test-cases
description: Use when reviewing test cases, test coverage, assertions, mocks, reliability, or test maintainability.
---

# Review Test Cases

Review what the tests establish, not just whether they pass or mirror the
implementation. Follow the dispatcher's
[preference resolution](../SKILL.md#preference-resolution) and read the
effective preference it supplies, if available. The adjacent
[personal-preference.md](personal-preference.md) is a default, not proof of
an installed user's effective preference. Report unavailable preferences
without assuming their contents. Treat preferences as personal guidance, not
universal requirements; consider applicable project guidance and report
relevant conflicts.

1. Establish intended behavior from available requirements, contracts,
   regression evidence, and risks independently of the implementation. Note
   missing evidence and uncertainty rather than deriving necessity solely from
   the current code.
2. For each important case, ask whether the test exercises the intended
   behavior and its assertions distinguish the required outcome from plausible
   incorrect outcomes. Examine mocks and stubs: a test of the stub alone does
   not establish the application's behavior, and excessive mocking can hide
   meaningful interactions or failures.
3. Examine distinct value: normal behavior, boundaries, failure paths, and
   regressions appropriate to the evidenced risks. Similar tests may protect
   different behavior; apparent repetition alone is not sufficient to remove
   them.
4. Assess reliability, isolation, readable intent, and helpers. Identify
   nondeterminism, hidden setup or assertions, and unnecessary complexity when
   they have a concrete consequence. Assess test length for evidence that it
   obscures intent or makes failures harder to diagnose; length alone is not a
   defect. Recommend proportionate, portable improvements appropriate to the
   project's language and framework.
5. Recommend deletion or consolidation only when evidence supports retaining
   the required distinct coverage. Check contracts, history and regression
   context where available. If significance is unknown, seek evidence or
   suggest characterization before changing coverage; do not claim removal is
   safe.
6. Report actionable findings with location, evidence, consequence, and a
   proportionate correction, distinguishing uncertainty from observed facts.
   Follow Review's impact and confidence policy.

Coordinate with [principles](../principles/reference.md) for general design and testability,
[design-patterns](../design-patterns/reference.md) for collaboration and design alternatives, and
[smells/refactoring](../smells-refactoring/reference.md) for smells and behavior-preserving
refactoring. This skill focuses on test-case value and validity; report an
underlying issue once rather than duplicating it across skills.
