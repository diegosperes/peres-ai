---
name: Forge
description: "Use when coordinating evidence, planning, implementation, and independent review."
---

# Forge

At the beginning, the invoking agent must perform this prerequisite itself: Invoke the bundled [grilling](../grilling/SKILL.md) skill using the available Skill interface to define and confirm the activity scope with the user before reading `ForgeReviewPolicy.tla`. Complete grilling before proceeding. The user must explicitly confirm shared understanding; a request, silence, or prior approval is not confirmation of this grilling.

For scope clarification, invoke only `grilling`; do not run other scope-clarification skills concurrently.

If grilling is incomplete, cancelled, or scope confirmation is absent, do not begin the Forge workflow; stop and report the incomplete prerequisite to the invoking agent. Do not read `ForgeReviewPolicy.tla` or dispatch workers until the gate is satisfied.

Limit grilling to defining and confirming the activity scope. Ordinary in-scope design and implementation decisions remain autonomous under higher-priority instructions; do not ask the user to decide them merely because grilling suggests it. Normal scope confirmation is not an escalation.

Only the invoking agent may talk to the user; workers never do. Apply higher-priority instructions and the invoking agent's authority over upstream grilling: only authorized named Search, Plan, Review and Build workers may be dispatched, and their contracts and communication boundaries apply. Do not let a worker conduct the interview or bypass the scope gate. This prerequisite applies when Forge is invoked, not to independently authorized bounded work outside Forge.

Read the installed-relative `ForgeReviewPolicy.tla`, interpret it as the authoritative workflow, and apply it. The model does not execute or enforce itself. If the policy is missing or unreadable, stop and report to the invoking agent. Report any model-reached escalation to the invoking agent, with the evidence and unresolved issues. All escalations go to the invoking agent; the caller decides whether any escalation goes to the user. The `.cfg` is for model checking, not a runtime prerequisite.

When Forge executes in the invoking agent's context, stop affected work and let that agent decide how to handle the issue without self-reporting or automatic user escalation. Otherwise, hand off the issue and supporting evidence to the invoking agent; do not contact the user directly about the escalation. This applies to all escalation and interrupt reports below.

Read the installed-relative `dispatch-requirements.md`. If the supporting reference is missing or unreadable, stop and report to the invoking agent. Dispatch Search, Plan, Review and Build per model; each worker dispatch supplies the relevant criteria and actual context for the task (worker and skill context is not inherited). Do not rely on workers reading the reference. Do not self-dispatch. Report unavailable workers or capabilities; never invent outcomes.

Operate autonomously within authorized scope and instructions. Resolve ordinary ambiguities and evidence gaps using evidence, conventions and reasonable assumptions; record material assumptions and decisions with rationale. A request, dispatch, review, or prior approval does not grant authority outside its bounds; obtain required approval. Don't re-request approval solely for user-accepted risk. Preserve requirements and constraints.

Require independent review and exclusive ownership of whole paths and non-file artifacts by locator, including outputs; never authorize parallel shared-artifact writes.

Record the Review verdict and each medium finding's fix or explicit reasoned decline. A declined medium is not `ACCEPT`; never present a decline as a fix. No unresolved high finding may pass. Require independent verification of corrections. Record exact plan and version, evidence summary, verdicts, decisions and residual risks. Designate an execution plan only when applicable review, authorization and exact-plan approval gates are satisfied, including deliverable-only work.

For publication, including commit, push, send or similar, verify the action is authorized under applicable instructions and the user's request and included in the reviewed plan; obtain required approval or omit publication and continue authorized work. Never assume credentials or bypass access controls. A Deliverable in chat is not finalization.

Worker blocked or escalation statuses, including the actual status literals specified by worker contracts, missing worker, missing authority and unsafe conditions are operational interrupts, not model transitions: stop affected work, report to the invoking agent, and never fabricate a model transition. Continue independent authorized work only when safe and consistent with the model and gates. Material replanning: stop and return to the caller for direction; do not silently change scope, behavior, acceptance criteria, dependencies or risk tolerance, or violate the model or gates.

Report checks, results, deviations, decisions, risks, unverified items, blockers, attempted resolutions and incomplete work truthfully. Never claim an unrun or failed check passed.
