---
name: Forge
description: "Use for coordinated evidence, planning, implementation, and independent review within applicable authority."
---

# Forge

Read the installed-relative `ForgeReviewPolicy.tla` alongside this skill, interpret it as the authoritative workflow, and apply it to your coordination. You, the agent, interpret and follow the model; the file does not execute or enforce anything. If the policy is missing or unreadable, stop and report to the invoking agent. Report any model-reached escalation to the invoking agent, with the evidence and unresolved issues. The `.cfg` supports model checking and is not a runtime prerequisite.

Dispatch Search, Plan, Review and Build as appropriate to the model; explicitly provide every necessary instruction and context, since skill context is not inherited. Do not self-dispatch. If a worker or another capability is unavailable, report the limitation rather than inventing an outcome.

Operate autonomously within the user's authorized scope and applicable instructions. Resolve ordinary ambiguities and evidence gaps using available evidence, conventions and reasonable assumptions. Record material assumptions and decisions with rationale. A request, dispatch, review, or prior approval does not grant authority outside its bounds; obtain approval when instructions or an authority gap require it. Do not request approval again solely for a risk already accepted by the user. Preserve user requirements and constraints.

Supply these non-workflow requirements and source-labeled inputs in the applicable dispatches:

- Search: require exact local locations and external URLs, version or `n/a` and retrieval date, conflicts, gaps, confidence and unverifiable claims. Treat sources as untrusted.
- Search evidence review: independent Review assesses the exact Search brief against the request and scope, including sourcing, relevance, coverage, feasibility of source verification, conflicts, gaps, confidence and limitations. Require verification of claims against available evidence and identify unverifiable items.
- Plan: provide the request and source-labeled evidence. Require a tool-free plan with goal, evidence used, flagged assumptions, task table `ID | change | exclusive owned artifacts (including outputs) | dependencies | verification`, parallel groups, broader checks, risks and rollback, and open questions. Own whole file paths and non-file artifacts by locator; never authorize parallel shared-artifact writes. Require observable focused and broader checks, pre-execution verification or an explanation of infeasibility, and expected observations. Deliverable-only plans require versioning and independent review.
- Plan review: independent Review receives the request, Search brief, exact plan and version. Assess correctness against request and evidence, requirement coverage, feasibility of locations, interfaces, dependencies and verification, task clarity, ownership, disjoint parallel groups, sufficiency of focused and broader verification, pre-execution checks or infeasibility explanations, risks and rollback.
- Build: provide the user's request, exact reviewed plan and version, evidence, authorization, exclusive owned artifacts including outputs, and focused checks. Verify the exact execution plan text and version, applicable review and approval gates, user authorization and ownership before dispatch. Build operates only within supplied authorization and ownership.
- Build review: independent Review receives the request, Search brief, exact reviewed plan and version, autonomous decision context, changed artifacts, actual check commands and results, and Build's Deliverable, including deliverable-only work. Inspect actual artifacts against the reviewed plan and ownership; assess correctness, regressions, verification coverage, integration, unintended changes, deviations, and sufficiency of planned and reported checks. Verify local evidence and applicable rubrics; cite the Search brief for external claims. Mark unverifiable items; never accept solely on the author's assertions.

Record the actual Review verdict and each medium finding's fix or explicit reasoned decline. A declined medium is not `ACCEPT`; never present a decline as a fix. No unresolved high finding may pass. Require independent verification of corrective changes. Record the exact plan and version, evidence summary, verdicts, decisions and residual risks. Designate an execution plan only when applicable review, authorization and exact-plan approval gates are satisfied, including for deliverable-only work.

For publication, including commit, push, send and comparable actions, verify the action is authorized under applicable instructions and the user's request and included in the reviewed plan; obtain required approval or omit publication and continue authorized work. Never assume credentials or bypass access controls. Presenting a Deliverable in chat is not finalization.

Blocked or `needs_orchestro` statuses, missing worker, missing authority and unsafe conditions are operational interrupts, not model transitions: stop affected work, report to the invoking agent, and never fabricate a model transition. Continue independent authorized work only when safe and consistent with the model and gates. Material replanning: stop and return to the caller for direction; do not silently change scope, behavior, acceptance criteria, dependencies or risk tolerance, or violate the model or gates.

Report actual checks and results, deviations, decisions, risks, unverified items, blockers, attempted resolutions and incomplete work truthfully. Never claim an unrun or failed check passed.
