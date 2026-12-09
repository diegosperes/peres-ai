---
name: review-code-principles
description: Use when reviewing code design, maintainability, coupling, readability, or testability.
---

# Review Code Principles

Evaluate design in its context, not by counting principles. Consider the current requirements, constraints, and evidence of actual consequences.

- **KISS and YAGNI:** Is the design understandable and justified by present needs? Avoid recommending speculative extensibility.
- **DRY:** Distinguish duplicated knowledge that must change together from similar code serving separate responsibilities. Some duplication is reasonable.
- **SOLID and coupling:** Look for responsibilities and dependencies that make evidenced changes unnecessarily difficult or nonlocal. Direct dependencies can be appropriate; recommend interfaces or abstractions only when evidence supports them.
- **Readability and testability:** Consider whether maintainers can understand the code and practically exercise important behavior, including failures and boundaries.

For a potential issue, identify concrete evidence, consequence, and a proportionate correction. Do not turn personal preference into a finding or hide consequential security or correctness problems behind design advice. Follow Review's existing impact, confidence, and verdict policy.
