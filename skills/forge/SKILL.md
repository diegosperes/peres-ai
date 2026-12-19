---
name: Forge
description: "Use only when the user explicitly invokes the skill by name: `forge` alone or `forge <prompt>`. Do not trigger on incidental mentions of `forge`."
---

# Forge

Read the bundled [ForgeReviewPolicy.tla](ForgeReviewPolicy.tla) as the authoritative, declarative workflow. Interpret and follow it; it does not dispatch workers or enforce the workflow at runtime. The bundled `.cfg` is a model-checking example, not a runtime prerequisite.

- **Intent and roles.** The invoking agent invokes [grilling](../grilling/SKILL.md) with the user to clarify what they want, why, constraints, and success criteria. Once clear, summarize and continue without waiting for confirmation of the summary or asking for a separate approval. `Architects` are `software-architect` workers; `Engineers` are `software-engineer` workers. Distinct identities mean separate, independent worker dispatches, not the same worker reviewing under a different name.
- **Handoffs and ownership.** Give each worker the task context, relevant findings or artifacts, current version, scope, and checks; workers do not inherit this conversation or skill. Findings distinguish verified facts from assumptions and open questions. The reviewed plan includes actionable execution plans with dependencies, ownership, and verification. `TaskOutputs` are whole files and other outputs by locator, exclusively owned while work is active. Check for aliases and actual dependencies; serialize work that shares an output or depends on other changes.
- **Review and blockers.** Review findings against the evidence and intent; review the plan and execution plans together for fit, feasibility, dependencies, ownership, and verification; review the implementation against the reviewed plans and check how the outputs work together. Return material issues to the responsible authors and dispatch a fresh independent review only after meaningful corrections. If the policy is unavailable or a required skill, worker, or correction is blocked, stop affected work and report the blocker; do not advance on an unverified result.
