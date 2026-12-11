# Test Case Preferences Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Extend the bundled test-case general guidance with the approved, overridable readability and Go testing suggestions.

**Architecture:** Modify only the test-case specialist's existing general guidance, retaining its current contextual framing and suggestions. Check its language against the dispatcher and specialist safeguards using static review; this does not establish runtime behavior.

**Tech Stack:** Markdown, Git.

**Spec:** Approved conversation summary: language-agnostic tests should have one clear behavior or intention per case and descriptive names; aim for at most three lines per case excluding setup and simple helpers, without hiding important details to meet the target. Keep intention, expected outcome and assertions visible; avoid nested helper layers; mock the immediate dependency boundary and verify outcome and relevant arguments. Multiple assertions for the same behavior and useful failure messages are welcome. In Go, prefer small clear table-driven tests where appropriate without proliferating multiple small tables; show scenario inputs and expected outcomes in rows, keep shared assertions easy to find, and use `t.Parallel` as standard when state is independent. These are overridable defaults and must not weaken coverage or project conventions. The user selected general, not personal, guidance.

## Global Constraints

- Preserve the existing general-guidance framing, straight-line test suggestion, and deterministic synchronization or controllable time suggestion.
- Make all additions contextual, overridable suggestions rather than universal requirements; project conventions and higher-precedence guidance remain authoritative.
- Do not weaken distinct coverage or recommend deletion or consolidation without evidence.
- The implementation changes only `skills/review-code/test-cases/general-preferences.md`; no personal files, live installation, publication, or other changes are in scope.

## Review Focus

- A longer test needs important details: the three-line aspiration must not hide them or make length alone a defect.
- Similar tests protect distinct behavior: readability or table advice must not justify unsupported coverage loss.
- Project conventions or higher-precedence guidance differ: contextual suggestions must yield under the dispatcher precedence.
- A Go test shares mutable state: parallelism applies only with independent state.
- A mock tests only its own stub: check the application outcome and relevant boundary arguments, not the mock alone.

---

### Task 1: Extend and statically review test-case guidance

**Files:**
- Modify: `skills/review-code/test-cases/general-preferences.md`
- Inspect, without modification: `skills/review-code/SKILL.md`, `skills/review-code/test-cases/reference.md`, and `skills/review-code/general-preferences.md`
- Test: static review of the modified Markdown and `git diff --check` (no runtime test or live installation).

**Interfaces:**
- Consumes: the dispatcher precedence and test-case safety safeguards in the inspected files.
- Produces: contextual guidance for the test-case specialist, with no dispatcher interface change.

- [ ] **Step 1: Inspect current guidance and establish the baseline.** Read the four files above and run `git status --short` plus `git diff -- skills/review-code/test-cases/general-preferences.md`. Record pre-existing changes; preserve them. Confirm the dispatcher ranks mandatory safeguards, personal guidance and evidenced project conventions above specialist general guidance, and that the reference treats length alone as no defect and protects distinct coverage. If the actual baseline contradicts the spec or safe preservation is unclear, stop and report it.

- [ ] **Step 2: Update only the target file.** Retain its heading, contextual precedence statement and existing suggestions. Add concise language-agnostic suggestions covering each item in the Spec, including the three-line aspiration and its explicit exceptions. Add Go-specific suggestions covering appropriate small tables without multiplying tiny tables, visible row inputs and expected outcomes, discoverable shared assertions, and standard `t.Parallel` only with independent state. Phrase all as contextual defaults, not mandatory rules.

- [ ] **Step 3: Review the modified text against the Spec and Review Focus.** Check each approved point is present, intention and expected outcomes remain visible, mocks verify the application outcome as well as relevant arguments, and useful failure messages and multiple assertions for one behavior are allowed. Check all five Review Focus conditions in the actual text, including preserving coverage and the length exception; correct any gap in the target file.

- [ ] **Step 4: Check for conflicts with the dispatcher and safeguards.** Re-read the target alongside `skills/review-code/SKILL.md` and `skills/review-code/test-cases/reference.md`: confirm precedence, no universal line-count rule, no unsafe deletion or consolidation, and no override of project conventions or mandatory safeguards. Inspect `git diff -- skills/review-code/test-cases/general-preferences.md` to confirm existing guidance remains and changes are limited to the intended file. Stop and report any unresolved contradiction.

- [ ] **Step 5: Run the whitespace check and report limitations.** Run `git diff --check`; expected: exit 0 and no output. Run `git status --short` to identify all changes and distinguish any pre-existing work. Report the actual results, including failures or untracked-file limitations: `git diff --check` checks tracked diffs, not untracked files. State that these are static checks and neither runtime reviewer behavior nor live installation was verified. Do not commit, push, install, or publish.
