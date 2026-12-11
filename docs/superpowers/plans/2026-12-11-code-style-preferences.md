# Code Style Preferences Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add the approved general code-style defaults without turning preferences into automatic findings.

**Architecture:** Update the style specialist's bundled general guidance, reconciling existing suggestions with the new formatter policy while preserving unrelated guidance. The dispatcher continues to resolve precedence and deduplicate findings; no dispatcher or refactoring-specialist change is planned.

**Tech Stack:** Markdown, Git.

**Spec:** Summary of approved conversation (not a separate spec file): Prefer language-agnostic concise, focused, readable code, with clarity over shortness and short descriptive variable, function, method and type names. Code should be self-explanatory; do not suggest adding comments for readability. Consider clearly named helpers for difficult functions without excess navigation, and early returns when they reduce nesting and improve readability. A helper is worthwhile if it expresses a meaningful named concept **or** removes substantial repetition, and makes the whole easier to follow. Leave mechanical formatting to the established formatter; neither imitate messy existing formatting nor flag auto-fixable issues. Coordinate style and refactoring to avoid duplicate findings. In Go, use `gofmt` rather than individual mechanical formatting findings. Preferences alone are not findings: require a concrete readability consequence and proportionate improvement.

## Global Constraints

- General guidance is contextual, not personal or mandatory; dispatcher precedence and mandatory safeguards remain authoritative.
- Preserve existing work and nonconflicting guidance. Starting from a blank slate for design does not authorize deletion of existing content.
- Implementation scope is only `skills/review-code/style/general-preferences.md`; inspect other files read-only. Stop if resolving a conflict requires an unauthorized change or deletion.
- No installation, commit, push, or publication is authorized by this plan.

## Review Focus

- Personal guidance or evidenced project conventions conflict: dispatcher precedence wins.
- Mechanical formatting is messy or auto-fixable: use the established formatter, not an individual finding or imitation of the mess.
- A helper names a meaningful concept without repetition, or removes substantial repetition without naming a new concept: either can qualify, but only if overall comprehension improves.
- A difficult function is split into helpers that add navigation, or early returns obscure flow: do not recommend the change merely to satisfy a preference.
- Style and refactoring identify the same issue, or a preference has no concrete readability consequence: synthesize once, or do not report it as a finding.

---

### Task 1: Reconcile and verify style guidance

**Files:**
- Modify: `skills/review-code/style/general-preferences.md`
- Inspect read-only: `skills/review-code/SKILL.md`, `skills/review-code/general-preferences.md`, `skills/review-code/style/reference.md`, and `skills/review-code/smells-refactoring/reference.md`.
- Test: baseline and post-edit static scenario review, Git checks, and independent review; no runtime or installation test.

**Interfaces:**
- Consumes: dispatcher guidance precedence, evidence and synthesis rules; style and refactoring specialist safeguards.
- Produces: contextual style guidance consumed through the existing dispatcher, with no interface change.

- [ ] **Step 1: Establish baseline.** Run `git status --short --untracked-files=all`, `git diff --check`, and `git diff -- skills/review-code/style/general-preferences.md`; read all files above. Record pre-existing changes and preserve them, including any untracked test-case plan. Verify mandatory guidance > specialist personal > shared personal > evidenced project conventions > specialist general > shared general, and that the dispatcher deduplicates findings. Stop if ownership, baseline or safe reconciliation is unclear.

- [ ] **Step 2: Check the baseline against the approved scenarios.** Inspect the target text for all Spec points and the five Review Focus cases; record absent or conflicting guidance before editing. In particular, its current Go `gofmt` suggestion is compatible, while Python indentation, grouped imports and the optional 79-character limit could be read as individual mechanical review suggestions. The baseline is expected not to cover the new complete guidance; report the actual result rather than treating missing coverage as a test failure of existing behavior.

- [ ] **Step 3: Update only the target.** Retain the heading, contextual precedence framing and nonconflicting language-specific naming suggestions. Add every Spec preference with the helper's **OR** condition and overall-comprehension qualifier. Safely reconcile the existing Python mechanical examples with formatter ownership: retain useful contextual language information only if it cannot imply flagging auto-fixable formatting or overriding an established formatter. Keep Go naming guidance and make `gofmt` the Go formatting route. Do not remove unrelated content; stop if safe reconciliation requires unauthorized deletion or changes elsewhere.

- [ ] **Step 4: Run the scenario review.** Re-read the target and verify each Spec point and all five Review Focus cases explicitly: precedence; formatter and Go behavior; each independent helper rationale plus the overall-readability condition; excess navigation and conditional early returns; deduplication and concrete consequence with proportionate correction. Also verify no suggestion to add comments for readability and no preference treated as an automatic finding. Compare against the inspected dispatcher and specialist safeguards, and stop on unresolved contradiction.

- [ ] **Step 5: Inspect and independently review.** Run `git diff -- skills/review-code/style/general-preferences.md` and `git status --short --untracked-files=all`; verify only authorized edits were made and pre-existing work remains. Request an independent read-only review of the actual diff against the Spec, the five scenarios, precedence, and safeguards; resolve actionable issues within the owned file and repeat the relevant checks. If independent review is unavailable, report it as unverified rather than claiming it passed.

- [ ] **Step 6: Final checks and report.** Run `git diff --check` and `git diff --cached --check`; expected for each: exit 0 with no output. Report actual results and pre-existing work; Git diff checks do not cover untracked files. Report that static checks and independent review do not prove runtime reviewer behavior or a live installation. Do not commit, push, install, or publish.
