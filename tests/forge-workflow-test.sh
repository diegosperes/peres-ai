#!/bin/sh
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd -P)
T=$(mktemp -d "${TMPDIR:?set TMPDIR to an isolated task-owned directory}/forge-workflow.XXXXXX")
trap 'rm -rf "$T"' EXIT HUP INT TERM
mkdir -p "$T/home"
python3 - "$ROOT" "$T" <<'PY'
import hashlib, pathlib, re, sys
r = pathlib.Path(sys.argv[1])
t = pathlib.Path(sys.argv[2])
s = (r / "skills/forge/SKILL.md").read_text()
reference = r / "skills/forge/dispatch-requirements.md"
ref = reference.read_text() if reference.is_file() else ""
i = (r / "INSTALL.md").read_text()
def evaluate(s, ref, grilling_present=None, grilling_content=None, skill_dir=None):
 text = s + "\n" + ref
 if skill_dir is None:
    skill_dir = r / "skills/forge"
 link = "[grilling](../grilling/SKILL.md)"
 if grilling_present is None:
    grilling_present = (r / "skills/grilling/SKILL.md").is_file() and (r / "skills/grilling/LICENSE").is_file()
 if grilling_content is None:
    skill_path = r / "skills/grilling/SKILL.md"
    grilling_content = skill_path.read_bytes() if skill_path.is_file() else b""
 def has(pattern):
    return re.search(pattern, text, re.I | re.S) is not None
 def bullet_has(label, *requirements):
    lines = [line for line in ref.splitlines() if line.startswith("- " + label + ":")]
    return len(lines) == 1 and all(part.lower() in lines[0].lower() for part in requirements)
 return {
    "bundled grilling present": grilling_present,
    # SHA-256 of the upstream file fetched from the pinned commit, not a local fixture.
    "pinned grilling content": hashlib.sha256(grilling_content).hexdigest() == "f0596f6b01bf15857a2f237f1243cb70e38663d6bf44f13955c83fb0263ca5bb",
    "grilling relative link resolves": link in s and (skill_dir / "../grilling/SKILL.md").is_file(),
    "grilling skill interface invocation": "Invoke the bundled [grilling](../grilling/SKILL.md) skill using the available Skill interface" in s,
    "grilling gate before model": 0 <= s.find("Invoke the bundled " + link) < s.find("before reading `ForgeReviewPolicy.tla`") < s.find("Read the installed-relative `ForgeReviewPolicy.tla`") < s.find("Dispatch Search"),
     "scope confirmed by user": "define and confirm the activity scope with the user" in s.lower(),
     "grilling scope limit": has(r"limit grilling to defining and confirming (?:the )?activity scope"),
     "autonomous in-scope decisions": has(r"ordinary in-scope design and implementation decisions remain autonomous"),
     "scope confirmation not escalation": has(r"normal scope confirmation is not an escalation"),
     "same-context handoff": has(r"when forge executes in the invoking agent's context,\s*stop affected work and let that agent decide how to handle the issue without self-reporting or automatic user escalation"),
    "explicit confirmation required": re.search(r"the user must explicitly confirm shared understanding", s, re.I) is not None,
    "no implied confirmation": re.search(r"a request,\s*silence,\s*or prior approval is not confirmation of this grilling", s, re.I) is not None,
    "only invoking agent talks to user": re.search(r"only the invoking agent (?:may|can) (?:talk|speak) to the user[^.]*workers (?:never|must not)", s, re.I | re.S) is not None,
    "supporting reference exists": bool(ref.strip()),
    "reference read and fail closed": re.search(r"read[^.]*dispatch-requirements\.md`?\.\s*if[^.]*missing or unreadable[^.]*stop and report", s, re.I | re.S) is not None,
    "dispatch supplies criteria and context": re.search(r"each worker dispatch[^.]*relevant criteria[^.]*actual context", s, re.I | re.S) is not None,
    "search dispatch criteria": bullet_has("Search", "exact local locations, URLs", "version or `n/a`", "retrieval date", "conflicts, gaps, confidence and unverifiable claims", "distrust sources"),
    "search review rubric": bullet_has("Search evidence review", "exact Search brief against request and scope", "sourcing, relevance, coverage", "source verification feasibility", "conflicts, gaps, confidence and limitations", "verifies claims against available evidence", "marks unverifiable items"),
    "plan dispatch criteria": bullet_has("Plan", "request and source-labeled evidence", "tool-free plan", "goal, evidence, flagged assumptions", "ID | change | exclusive owned artifacts (including outputs) | dependencies | verification", "parallel groups, broader checks, risks, rollback and open questions", "whole paths and non-file artifacts by locator", "never authorize parallel shared-artifact writes", "observable focused and broader checks", "pre-execution verification or infeasibility explanation", "expected observations", "Deliverable-only plans require versioning and independent review"),
    "plan review rubric": bullet_has("Plan review", "request, Search brief, exact plan and version", "correctness against request and evidence", "requirement coverage", "feasibility of locations, interfaces, dependencies and verification", "task clarity, ownership, disjoint parallel groups", "focused and broader checks", "pre-execution checks or infeasibility explanations", "risks and rollback"),
    "build dispatch criteria": bullet_has("Build", "user's request, exact reviewed plan and version, evidence, authorization, exclusive owned artifacts including outputs, and focused checks", "verify exact execution plan text and version", "applicable review and approval gates, user authorization and ownership", "only within supplied authorization and ownership"),
    "build review rubric": bullet_has("Build review", "request, Search brief, exact reviewed plan and version", "autonomous decision context, changed artifacts, actual check commands and results", "Build's Deliverable, including deliverable-only work", "Inspect actual artifacts against reviewed plan and ownership", "correctness, regressions, verification coverage, integration, unintended changes, deviations", "sufficiency of planned and reported checks"),
    "build review evidence verification": bullet_has("Build review", "Verify local evidence and applicable rubrics", "cite the Search brief for external claims", "Mark unverifiable items", "never accept solely on author assertions"),
    "authoritative model": has(r"read\b[^.]*ForgeReviewPolicy\.tla[^.]*interpret[^.]*authoritative workflow[^.]*apply"),
    "missing policy": has(r"if the policy is missing or unreadable,\s*stop and report to the invoking agent"),
    "escalation recipient": has(r"report any model-reached escalation to the invoking agent\b"),
    "no caller-specific identity": not has(r"orchestro"),
    "all escalation handoff": has(r"all escalations[^.]*invoking agent[^.]*caller decides[^.]*user"),
    "no direct user escalation": not has(r"\b(?:(?:escalate|report (?:the )?(?:blockers?|escalation)|send (?:the )?escalation)\b[^.\n]{0,100}\b(?:directly )?to the user|notify the user of (?:blockers?|escalations?))\b"),
    "no stale workflow": not has(r"at most two|revision count|revision budget|step [0-9]|MaxAttempts|five attempts|two `REVISE`|"
                                r"\b(?:\d+|one|two|three|four|five|six|seven|eight|nine|ten)\s+(?:\w+\s+){0,3}(?:attempts?|retries|starts)\b|"
                                r"\b(?:number|maximum|limit)\s+of\s+(?:attempts?|retries|starts)\b[^.]*\b(?:\d+|one|two|three|four|five|six|seven|eight|nine|ten)\b|"
                                r"\b(?:search|plan|build)\b`?\s*(?:then|→|->|followed by|comes before)\s*`?(?:search|plan|build)\b"),
    "no numbered workflow": not re.search(r"(?m)^\d+\. ", text),
    "review inputs": all(x in text for x in ("Search brief", "exact plan", "version", "source", "independent")),
    "search review criteria": all(x in text.lower() for x in ("sourcing", "relevance", "coverage", "feasibility", "conflicts", "gaps", "confidence", "limitations")),
    "safety gates": all(x in s for x in ("medium", "ownership", "self-dispatch")),
    "declined medium is not acceptance": has(r"\ba declined medium is not `accept`"),
    "unresolved high prohibition": has(r"\bno unresolved high finding may pass\b"),
    "independent search review": has(r"search evidence review:\s*independent review assesses\b"),
    "independent plan review": has(r"plan review:\s*independent review receives\b"),
    "independent build review": has(r"build review:\s*independent review receives\b"),
    "authority boundary": has(r"a request,\s*dispatch,\s*review,\s*or prior approval does not grant authority outside its bounds"),
    "exact-plan approval gate": has(r"designate an execution plan only when applicable review,\s*authorization and exact-plan approval gates are satisfied"),
    "publication authorization gate": has(r"for publication,[^.]*verify the action is authorized under applicable instructions and the user's request and included in the reviewed plan"),
    "publication approval gate": has(r"for publication,[^.]*obtain required approval or omit publication"),
    "operational interrupts": all(x in s.lower() for x in ("operational interrupt", "worker blocked", "escalation statuses", "contract", "missing worker", "missing authority", "unsafe", "fabricate", "material replanning")),
    "contract status coverage": has(r"worker blocked or escalation statuses,\s*including the actual status literals specified by worker contracts"),
    "interrupt handling": has(r"worker blocked or escalation statuses[^.]*missing worker,\s*missing authority and unsafe conditions are operational interrupts,\s*not model transitions:\s*stop affected work,\s*report to the invoking agent,\s*and never fabricate a model transition"),
    "material replanning handoff": has(r"material replanning:\s*stop and return to the caller for direction"),
    "installer model reference": "ForgeReviewPolicy.tla" in i and "search` → `plan" not in i,
}
checks = evaluate(s, ref)
clarification_sentence = "For scope clarification, invoke only `grilling`; do not run other scope-clarification skills concurrently."
def no_mandatory_brainstorming(skill):
    return re.search(
        r"(?:must|only after)[^.]*brainstorming|brainstorming[^.]*must",
        skill, re.I | re.S) is None
clarification_checks = {
    "scope clarification is limited to grilling": clarification_sentence in s,
    "grilling prerequisite and explicit confirmation preserved": (
        "Invoke the bundled [grilling](../grilling/SKILL.md) skill using the available Skill interface"
        in s and "The user must explicitly confirm shared understanding" in s
        and "a request, silence, or prior approval is not confirmation of this grilling" in s
    ),
    "incomplete grilling blocks Forge workflow": re.search(
        r"if grilling is incomplete,\s*cancelled,\s*or scope confirmation is absent,[^.]*do not begin the forge workflow",
        s, re.I | re.S) is not None,
    "no mandatory brainstorming sequence": no_mandatory_brainstorming(s),
    "other scope clarification skills are not concurrent": (
        re.search(r"do not run other scope-clarification skills concurrently", s, re.I) is not None
        and re.search(r"(?:run|invoke|perform)[^.\n]*brainstorming[^.\n]*concurrently", s, re.I) is None
    ),
}
checks["no caller-specific identity in active Forge material"] = not any(
    re.search(r"orchestro", p.read_text(), re.I)
    for p in (r / "skills/forge").rglob("*") if p.is_file()
)
# Extract the actual output status lists without depending on a YAML package.
worker_statuses = {}
for worker in ("search", "plan", "review", "build"):
    contract = (r / f"agents/{worker}.contract.yaml").read_text()
    match = re.search(r"(?m)^  statuses:\s*\n((?:    - [^\n]+\n)+)", contract)
    if not match:
        raise SystemExit(f"FAIL: missing output status list for {worker}")
    values = re.findall(r"(?m)^    - (\S+)\s*$", match.group(1))
    blocked = [value for value in values if value == "blocked"]
    escalation = [value for value in values if value.startswith("needs_")]
    if len(blocked) != 1 or len(escalation) != 1:
        raise SystemExit(f"FAIL: expected one blocked and one escalation status in {worker}: {values}")
    worker_statuses[worker] = (blocked[0], escalation[0])

def status_handoff_text(skill, kind):
    # These are assertions about the instruction, not an agent runtime simulator.
    return (re.search(rf"worker {kind} or escalation statuses" if kind == "blocked"
                      else r"worker blocked or escalation statuses", skill, re.I) is not None
            and re.search(r"including the actual status literals specified by worker contracts", skill, re.I) is not None
            and re.search(r"stop affected work, report to the invoking agent, and never fabricate a model transition", skill, re.I) is not None)
def contradictory_status_exception(text, worker, status):
    # Conservative textual detection of representative conflicting directives.
    unsafe = r"\b(?:continue affected work without reporting|skip (?:the )?handoff|treat (?:it|the status) as complete)\b"
    return any(re.search(rf"\b{re.escape(worker)}\b", sentence, re.I)
               and re.search(rf"(?<![\w]){re.escape(status)}(?![\w])", sentence, re.I)
               and re.search(unsafe, sentence, re.I)
               for sentence in re.split(r"[.!?\n]+", text))

for kind in ("blocked", "escalation"):
    checks[f"generic {kind} status instruction (textual)"] = status_handoff_text(s, kind)
for worker, statuses in worker_statuses.items():
    for kind, status in zip(("blocked", "escalation"), statuses):
        checks[f"no detected {worker} {kind} status exception (textual)"] = not contradictory_status_exception(s + "\n" + ref, worker, status)
for name, passed in checks.items():
    print(("PASS: " if passed else "FAIL: ") + name)
for name, passed in clarification_checks.items():
    print(("PASS: " if passed else "FAIL: ") + name)
mutations = [
    ("grilling expands beyond scope", "grilling scope limit",
     "Limit grilling to defining and confirming the activity scope",
     "Expand grilling to every design decision"),
    ("design decisions require user", "autonomous in-scope decisions",
     "Ordinary in-scope design and implementation decisions remain autonomous",
     "Ordinary in-scope design and implementation decisions require user input"),
    ("scope confirmation is escalation", "scope confirmation not escalation",
     "Normal scope confirmation is not an escalation",
     "Normal scope confirmation is an escalation"),
    ("caller self report", "same-context handoff",
     "When Forge executes in the invoking agent's context, stop affected work and let that agent decide how to handle the issue without self-reporting or automatic user escalation",
     "When Forge executes in the invoking agent's context, report to itself without stopping"),
    ("declined medium acceptance", "declined medium is not acceptance",
     "A declined medium is not `ACCEPT`",
     "A declined medium is `ACCEPT`"),
    ("material replanning handoff", "material replanning handoff",
     "Material replanning: stop and return to the caller for direction",
     "Material replanning: continue without returning to the caller for direction"),
    ("attempt count prose", "no stale workflow", "",
     "\nEach phase permits five total attempts.\n"),
    ("attempt count digits", "no stale workflow", "",
     "\nEach phase permits 5 total attempts.\n"),
    ("attempt count maximum", "no stale workflow", "",
     "\nThe maximum number of attempts per phase is five.\n"),
    ("unresolved high", "unresolved high prohibition",
     "No unresolved high finding may pass.",
     "An unresolved high finding may pass."),
    ("independent search review", "independent search review",
     "Search evidence review: independent Review assesses",
     "Search evidence review: the author assesses"),
    ("independent plan review", "independent plan review",
     "Plan review: independent Review receives",
     "Plan review: the author receives"),
    ("independent build review", "independent build review",
     "Build review: independent Review receives",
     "Build review: the author receives"),
    ("authority boundary", "authority boundary",
     "A request, dispatch, review, or prior approval does not grant authority outside its bounds",
     "A request, dispatch, review, or prior approval grants authority outside its bounds"),
    ("blocked interrupt", "interrupt handling",
     "stop affected work, report to the invoking agent, and never fabricate a model transition",
     "continue affected work without reporting and fabricate a model transition"),
    ("escalation recipient", "escalation recipient",
     "Report any model-reached escalation to the invoking agent, with the evidence and unresolved issues.",
     "Report any model-reached escalation, with the evidence and unresolved issues."),
    ("caller-specific identity", "no caller-specific identity", "", "\nOrchestro controls Forge.\n"),
    ("caller decides user escalation", "all escalation handoff",
     "All escalations go to the invoking agent; the caller decides whether any escalation goes to the user.",
     "All escalations go to the invoking agent."),
    ("direct escalation to user", "no direct user escalation", "", "\nEscalate directly to the user.\n"),
    ("notify user of blockers", "no direct user escalation", "", "\nNotify the user of blockers.\n"),
    ("contract status omitted", "contract status coverage",
     "including the actual status literals specified by worker contracts",
     "ignoring the actual status literals specified by worker contracts"),
    ("phase sequence", "no stale workflow", "", "\nSearch then Plan then Build.\n"),
    ("phase arrow sequence", "no stale workflow", "", "\n`Search` → `Plan` → `Build`.\n"),
    ("phase prose sequence", "no stale workflow", "", "\nSearch comes before Plan.\n"),
    ("exact approval", "exact-plan approval gate",
     "Designate an execution plan only when applicable review, authorization and exact-plan approval gates are satisfied",
     "Designate an execution plan without requiring applicable review, authorization or exact-plan approval gates"),
    ("publication authorization", "publication authorization gate",
     "verify the action is authorized under applicable instructions and the user's request and included in the reviewed plan",
     "publication need not be authorized or included in the reviewed plan"),
    ("publication approval", "publication approval gate",
     "obtain required approval or omit publication and continue authorized work",
     "publication may proceed without required approval"),
]
mutants_ok = True
for worker, statuses in worker_statuses.items():
    for kind, status in zip(("blocked", "escalation"), statuses):
        for target, suffix in (("skill", "continue affected work without reporting"),
                               ("reference", "skip the handoff")):
            contradiction = f"\nFor {worker.title()} status `{status}`, {suffix}.\n"
            text = (s + contradiction + "\n" + ref if target == "skill"
                    else s + "\n" + ref + contradiction)
            caught = contradictory_status_exception(text, worker, status)
            print(("PASS: " if caught else "FAIL: ") + f"contradictory {worker} {kind} exception in {target} rejected")
            mutants_ok &= caught
for kind, before, after in [
    ("blocked", "Worker blocked or escalation statuses", "Worker escalation statuses"),
    ("escalation", "Worker blocked or escalation statuses", "Worker blocked statuses"),
]:
    if s.count(before) != 1:
        raise SystemExit("FAIL: worker status mutation anchor missing or ambiguous")
    caught = not status_handoff_text(s.replace(before, after, 1), kind)
    print(("PASS: " if caught else "FAIL: ") + f"mutant omitted generic {kind} status instruction (textual)")
    mutants_ok &= caught
missing_target = t / "missing-target/forge"
missing_target.mkdir(parents=True)
target_results = evaluate(s, ref, skill_dir=missing_target)
target_failures = [key for key, passed in target_results.items() if not passed]
target_caught = target_failures == ["grilling relative link resolves"]
print(("PASS: " if target_caught else "FAIL: ") + "mutant missing linked target; actual failures: " + repr(target_failures))
mutants_ok &= target_caught
missing_grilling_caught = not evaluate(s, ref, grilling_present=False)["bundled grilling present"]
print(("PASS: " if missing_grilling_caught else "FAIL: ") + "missing bundled grilling rejected")
mutants_ok &= missing_grilling_caught
confirmation = "The user must explicitly confirm shared understanding; a request, silence, or prior approval is not confirmation of this grilling."
for name, replacement, expected in [
    ("implicit confirmation", "Shared understanding may be assumed; a request, silence, or prior approval is not confirmation of this grilling.", "explicit confirmation required"),
    ("silence counts as confirmation", "The user must explicitly confirm shared understanding; silence counts as confirmation of this grilling, but prior approval does not.", "no implied confirmation"),
    ("prior approval counts as confirmation", "The user must explicitly confirm shared understanding; prior approval counts as confirmation of this grilling, but silence does not.", "no implied confirmation"),
]:
    if s.count(confirmation) != 1:
        raise SystemExit("FAIL: confirmation mutation anchor is missing or ambiguous")
    results = evaluate(s.replace(confirmation, replacement), ref)
    failed = [key for key, passed in results.items() if not passed]
    caught = failed == [expected]
    print(("PASS: " if caught else "FAIL: ") + "mutant " + name + "; actual failures: " + repr(failed))
    mutants_ok &= caught
for name, content in [("empty grilling", b""), ("altered grilling", (r / "skills/grilling/SKILL.md").read_bytes() + b"\nAltered.\n")]:
    results = evaluate(s, ref, grilling_content=content)
    failed = [key for key, passed in results.items() if not passed]
    caught = failed == ["pinned grilling content"]
    print(("PASS: " if caught else "FAIL: ") + "mutant " + name + "; actual failures: " + repr(failed))
    mutants_ok &= caught
for name, expected, before, after in mutations:
    if before and (s.count(before) + ref.count(before)) != 1:
        raise SystemExit("FAIL: mutation anchor is missing or ambiguous: " + name)
    mutated = s.replace(before, after, 1) if before and before in s else s if before else s + after
    mutated_ref = ref.replace(before, after, 1) if before and before in ref else ref
    path = t / ("mutant-" + name.replace(" ", "-") + ".md")
    path.write_text(mutated)
    results = evaluate(path.read_text(), mutated_ref)
    failed = [key for key, passed in results.items() if not passed]
    caught = failed == [expected]
    print(("PASS: " if caught else "FAIL: ") + "mutant " + name +
          (" rejected by " if caught else " expected only " + expected + "; actual failures: ") +
          (expected if caught else repr(failed)))
    mutants_ok &= caught
for name, skill, supporting, expected in [
    ("missing reference", s, "", "supporting reference exists"),
    ("missing fail-closed instruction", s.replace("If the supporting reference is missing or unreadable, stop and report to the invoking agent.", "Ignore a missing reference."), ref, "reference read and fail closed"),
    ("missing dispatch context", s.replace("each worker dispatch supplies the relevant criteria and actual context", "workers know their own criteria"), ref, "dispatch supplies criteria and context"),
    ("missing grilling gate", s.replace("Invoke the bundled [grilling](../grilling/SKILL.md) skill using the available Skill interface to define and confirm the activity scope with the user before reading `ForgeReviewPolicy.tla`.", "Skip grilling."), ref, "grilling gate before model"),
]:
    if ref and name != "missing reference" and skill == s:
        raise SystemExit("FAIL: mutation anchor is missing: " + name)
    caught = not evaluate(skill, supporting)[expected]
    print(("PASS: " if caught else "FAIL: ") + "mutant " + name)
    mutants_ok &= caught
for name, mutant, expected in [
    ("missing scope-clarification limit", s.replace(clarification_sentence, "Clarify scope as needed."), "scope clarification is limited to grilling"),
    ("mandatory brainstorming added", s + "\nThe invoking agent must invoke brainstorming after grilling.", "no mandatory brainstorming sequence"),
]:
    if expected == "scope clarification is limited to grilling":
        passed = clarification_sentence not in mutant
    else:
        passed = not no_mandatory_brainstorming(mutant)
    print(("PASS: " if passed else "FAIL: ") + "mutant " + name)
    mutants_ok &= passed
build_bullet = next((line for line in ref.splitlines(keepends=True) if line.startswith("- Build:")), "")
evidence_rule = ("Verify local evidence and applicable rubrics; cite the Search brief for external claims. "
                 "Mark unverifiable items; never accept solely on author assertions.")
for name, before, after, expected in [
    ("deleted Build dispatch", build_bullet, "", "build dispatch criteria"),
    ("blind author acceptance", evidence_rule, "Accept author assertions without verifying evidence.", "build review evidence verification"),
    ("search without source details", "exact local locations, URLs", "source descriptions", "search dispatch criteria"),
    ("search review without verification", "verifies claims against available evidence", "accepts claims", "search review rubric"),
    ("plan without task fields", "ID | change | exclusive owned artifacts (including outputs) | dependencies | verification", "ID | change", "plan dispatch criteria"),
    ("plan review without request and evidence", "correctness against request and evidence", "formatting", "plan review rubric"),
    ("build review without actual artifacts", "Inspect actual artifacts against reviewed plan and ownership", "Accept artifact descriptions", "build review rubric"),
]:
    if not before or ref.count(before) != 1:
        raise SystemExit("FAIL: mutation anchor is missing or ambiguous: " + name)
    results = evaluate(s, ref.replace(before, after, 1))
    failed = [key for key, passed in results.items() if not passed]
    caught = failed == [expected]
    print(("PASS: " if caught else "FAIL: ") + "mutant " + name +
          (" rejected by " + expected if caught else "; actual failures: " + repr(failed)))
    mutants_ok &= caught
if not all(checks.values()) or not all(clarification_checks.values()) or not mutants_ok: sys.exit(1)
PY
printf 'y\n' | HOME="$T/home" sh "$ROOT/install.sh" > "$T/install.out"
cmp "$ROOT/skills/forge/SKILL.md" "$T/home/.config/opencode/skills/forge/SKILL.md"
echo 'PASS: Forge skill installed byte-identically'
for ext in tla cfg; do
  cmp "$ROOT/skills/forge/ForgeReviewPolicy.$ext" "$T/home/.config/opencode/skills/forge/ForgeReviewPolicy.$ext"
done
for file in SKILL.md LICENSE; do
  cmp "$ROOT/skills/grilling/$file" "$T/home/.config/opencode/skills/grilling/$file"
done
echo 'PASS: bundled grilling skill and license installed byte-identically'
python3 - "$T/home/.config/opencode/skills/forge/SKILL.md" <<'PY'
import pathlib, sys
skill = pathlib.Path(sys.argv[1])
link = "[grilling](../grilling/SKILL.md)"
assert link in skill.read_text() and (skill.parent / "../grilling/SKILL.md").is_file(), "installed grilling link missing or unresolved"
print("PASS: installed grilling relative link resolves")
PY
cmp "$ROOT/skills/forge/dispatch-requirements.md" "$T/home/.config/opencode/skills/forge/dispatch-requirements.md"
echo 'PASS: actual model and cfg installed byte-identically'
echo 'PASS: supporting reference installed byte-identically'

# Native orchestration migration assertions and isolated adversarial fixtures.
# Check the caller's installed copy, not the copy just created in $T/home.
# Synthetic runs set HOME to a fixture home holding the independent copy.
python3 - "$ROOT" "${HOME:?set HOME to the installed agent home}/.config/opencode/agents/orchestro.md" <<'PYFIX'
import json, pathlib, re, sys
root=pathlib.Path(sys.argv[1])
agent_path=root/'agents/orchestro.md'
installed_path=pathlib.Path(sys.argv[2])
if installed_path.is_symlink() or not installed_path.is_file():
 raise SystemExit(f'FAIL: installed Orchestro agent is not a regular file: {installed_path}')
if agent_path.samefile(installed_path):
 raise SystemExit('FAIL: repository and installed Orchestro agents must be distinct files')
# Decode without newline translation so equality catches any byte difference.
a=agent_path.read_bytes().decode('utf-8')
installed_b=installed_path.read_bytes().decode('utf-8')
guide=(root/'INSTALL.md').read_text()
def checks(agent, install, installed):
 return {
  'installed copy equality': agent==installed,
  'native parallelism': bool(re.search(r'independent tasks.*parallel',agent,re.I|re.S)),
  'whole path disjoint': bool(re.search(r'disjoint whole-path ownership',agent,re.I)),
  'shared artifact exclusivity': bool(re.search(r'Never assign overlapping mutable paths or shared artifacts',agent,re.I)),
  'Forge retained': 'Forge' in agent and 'grilling' in agent and 'independent review' in agent,
  'root cause and regression': 'root-cause debugging' in agent and 'regression tests' in agent,
  'Superpowers optional removed': 'Superpowers brainstorming' not in agent,
  'guide native and cache disclosure': 'existing cached Superpowers installation and its skills may' in install and 'cached files are not deleted' in install,
  'guide no active install requirements': '## 5. Native orchestration and plugin configuration' in install and bool(re.search(r'No Superpowers installation, version check, release\s+lookup, or update is required',install)) and 'official instructions' not in install,
  'guide no stale Superpowers version or release gate': not re.search(r'Superpowers.{0,80}(?:2\.0\.4|6\.4\.1|7\.0\.2|plugin check|newer .*release)',install,re.I|re.S),
  'guide disjoint ownership': 'disjoint whole-path ownership' in install,
  'guide Forge/grilling retained': 'Forge' in install and 'grilling' in install and 'independent review' in install,
 }
base=checks(a,guide,installed_b)
failures=[k for k,v in base.items() if not v]
if failures:
 raise SystemExit(f'FAIL: positive native migration baseline failed: {failures!r}')
print('PASS positive migration baseline: A/B distinct files match and all criteria hold')
bad_version_guide, changed=re.subn(r'No Superpowers installation, version check, release\s+lookup, or update is required', 'Superpowers 6.4.1 is required', guide)
assert changed==1, 'version-requirement mutation fixture did not alter the guide'
bad_release_guide=guide+'\nCheck newer Superpowers releases and run `opencode plugin check`.\n'
for name,agent,install,expected,*installed in [
 ('reintroduced dependency',a+'\nRequire Superpowers brainstorming.\n',guide,'Superpowers optional removed'),
 ('missing parallelism',a.replace('dispatch independent tasks in parallel','dispatch tasks'),guide,'native parallelism'),
 ('overlap/shared output',a.replace('Never assign overlapping mutable paths or shared artifacts to concurrent workers;','Workers may share mutable files;'),guide,'shared artifact exclusivity'),
 ('lost authority/workflow',a.replace('Do not weaken Forge, grilling, independent review, or the permitted roles and authorizations.',''),guide,'Forge retained'),
 ('stale guide install step',a,guide+'\nInstall Superpowers from the official instructions.\n','guide no active install requirements'),
 ('stale Superpowers version requirement',a,bad_version_guide,'guide no active install requirements'),
 ('stale Superpowers release check',a,bad_release_guide,'guide no stale Superpowers version or release gate'),
 ('divergent installed copy',a,guide,'installed copy equality',a+'delta'),
 ('missing retained practice',a.replace('root-cause debugging','debugging'),guide,'root cause and regression'),
]:
 result=checks(agent,install,installed[0] if installed else installed_b); failures=[k for k,v in result.items() if not v]
 assert expected in failures,(name,failures)
 print('PASS fixture rejected for intended reason:',name,expected)
# JSONC lexical mutation fixtures: lexical scan must ignore comments/strings/nested data, and reject unexpected or ambiguous root registrations.
def scan(text):
 depth=0; i=0; roots=[]; n=len(text)
 while i<n:
  if text[i].isspace(): i+=1; continue
  if text.startswith('//',i):
   j=text.find('\n',i); i=n if j<0 else j; continue
  if text.startswith('/*',i):
   j=text.find('*/',i+2)
   if j<0: raise ValueError('comment')
   i=j+2; continue
  if text[i]=='"':
   start=i; i+=1
   while i<n:
    if text[i]=='\\': i+=2; continue
    if text[i]=='"': i+=1; break
    i+=1
   else: raise ValueError('string')
   value=json.loads(text[start:i])
   if depth==1 and value=='plugins': roots.append(i)
   continue
  c=text[i]
  if c in '{[': depth+=1
  elif c in '}]':
   depth-=1
   if depth<0: raise ValueError('syntax')
  i+=1
 if depth!=0 or len(roots)!=1: raise ValueError('root-key-count')
 i=roots[0]
 while i<n and text[i].isspace(): i+=1
 if i>=n or text[i]!=':': raise ValueError('syntax')
 return True

for fixture in [
 ('missing registration','{}','root-key-count'),
 ('duplicate registration','{"plugins":[],"plugins":[]}','root-key-count'),
 ('string/comment decoy','{"x":"plugins: []",/* plugins: [] */"plugins":[]} ',None),
 ('nested-only','{"nested":{"plugins":[]}}','root-key-count'),
 ('unexpected top-level entry','{"plugins":[],"other":{}}',None),
]:
 name,text,err=fixture
 try: scan(text); failed=False
 except ValueError as e: failed=str(e)==err if err else True
 assert failed==(err is not None),(name,failed,err)
 print('PASS JSONC fixture:',name)
PYFIX
