---
name: write-execution-plan
description: Use to turn every task in an existing plan into its own actionable execution plan, including the interface changes that apply to that task.
---

# Write Execution Plan

1. Read `~/sdd/<task>/plan.md` in full and list every task by its stable ID from the plan. `~` is the invoking user's home directory; `<task>` is the existing task directory identified by context. Do not use a repository-relative substitute. If the directory, source plan, or any task ID is missing or ambiguous, ask for clarification rather than guessing or inventing an ID.
2. Read the relevant code, including affected callers, tests, and dependencies. Identify the interface additions, updates, or deletions that apply to each task, based on the source plan, the task's ID and scope, and the relevant code. Distinguish confirmed cases where no interface changes are needed from unresolved interface questions.
3. Write one Markdown file per task at `~/sdd/<task>/<task-id>-execution-plan.md`, using the exact stable ID. Keep each file aligned with the source plan and include:
   - The task's goal.
   - Exact files and components affected, what to add, update, or delete, and the interface changes that apply to this task (or whether none are needed or questions remain).
   - Dependencies and ordered, concrete implementation steps.
   - Verification commands and expected outcomes, where known.
   - Open questions or blockers; do not invent paths, symbols, or requirements.
4. Check that every source task maps to exactly one distinct execution file. Preserve existing work: never overwrite an unrelated file or silently replace an existing execution plan. If an existing file cannot be reused as-is, ask before changing it. Report which files were written or reused and which tasks are blocked; do not claim completion with missing outputs.

Write plans only; do not modify the source plan or implement the tasks.

## Useful skills

| Skill name | When |
| --- | --- |
| `write-interfaces` | When identifying interface additions, updates, or deletions for each planned task. |
