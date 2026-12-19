---
name: Forge
description: "Use only when the user explicitly invokes the skill by name: `forge` alone or `forge <prompt>`. Do not trigger on incidental mentions of `forge`."
---

# Forge

Read the bundled [ForgeReviewPolicy.tla](ForgeReviewPolicy.tla) as the authoritative, declarative workflow. Interpret and follow it; it does not dispatch workers or enforce the workflow at runtime. The bundled `.cfg` is a model-checking example, not a runtime prerequisite.

- **Intent.** Use [grilling](../grilling/SKILL.md) through the invoking agent to clarify what the user wants, why, constraints, and success criteria. After the interview, summarize the gathered context and any open issues, and escalate the confirmation and next-step decision to the invoking agent, not directly to the user. If the invoking agent conducted the interview itself, this is its own decision point, not a handoff or self-dispatch.
- **Confirmation and next steps.** The invoking agent decides autonomously whether user clarification or confirmation is needed under the user's authority and the applicable gates. Only that agent contacts the user, and only when needed. Do not act on the outcome or advance past intent while a required gate is unmet, including grilling's requirement for user-confirmed shared understanding. Never infer consent. Do not ask for separate confirmation when the applicable requirements are already satisfied.
- **Roles.** `Architects` are `software-architect` workers; `Engineers` are `software-engineer` workers. Distinct identities mean separate, independent worker dispatches, not the same worker reviewing under a different name.
- **Handoffs and ownership.** Give each worker the task context, relevant findings or artifacts, current version, scope, and checks; workers do not inherit this conversation or skill. Findings distinguish verified facts from assumptions and open questions. The reviewed plan includes actionable execution plans with dependencies, ownership, and verification. `TaskOutputs` are whole files and other outputs by locator, exclusively owned while work is active. Check for aliases and actual dependencies; serialize work that shares an output or depends on other changes.
- **Review and blockers.** Review findings against the evidence and intent; review the plan and execution plans together for fit, feasibility, dependencies, ownership, and verification; review the implementation against the reviewed plans and check how the outputs work together. Return material issues to the responsible authors and dispatch a fresh independent review only after meaningful corrections. If the policy is unavailable or a required skill, worker, or correction is blocked, stop affected work and report the blocker; do not advance on an unverified result.
