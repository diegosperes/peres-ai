#!/bin/sh
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd -P)
T=$(mktemp -d "${TMPDIR:?set TMPDIR to an isolated task-owned directory}/forge-workflow.XXXXXX")
trap 'rm -rf "$T"' EXIT HUP INT TERM
mkdir -p "$T/home"
python3 - "$ROOT" "$T" <<'PY'
import pathlib, re, sys
r = pathlib.Path(sys.argv[1])
t = pathlib.Path(sys.argv[2])
s = (r / "skills/forge/SKILL.md").read_text()
i = (r / "INSTALL.md").read_text()
def evaluate(s):
 def has(pattern):
    return re.search(pattern, s, re.I | re.S) is not None
 return {
    "authoritative model": has(r"read\b[^.]*ForgeReviewPolicy\.tla[^.]*interpret[^.]*authoritative workflow[^.]*apply"),
    "missing policy": has(r"if the policy is missing or unreadable,\s*stop and report to the invoking agent"),
    "escalation recipient": has(r"report any model-reached escalation to the invoking agent\b"),
    "no stale workflow": not has(r"at most two|revision count|revision budget|step [0-9]|MaxAttempts|five attempts|two `REVISE`|"
                                r"\b(?:\d+|one|two|three|four|five|six|seven|eight|nine|ten)\s+(?:\w+\s+){0,3}(?:attempts?|retries|starts)\b|"
                                r"\b(?:number|maximum|limit)\s+of\s+(?:attempts?|retries|starts)\b[^.]*\b(?:\d+|one|two|three|four|five|six|seven|eight|nine|ten)\b|"
                                r"\b(?:search|plan|build)\b`?\s*(?:then|→|->|followed by|comes before)\s*`?(?:search|plan|build)\b"),
    "no numbered workflow": not re.search(r"(?m)^\d+\. ", s),
    "review inputs": all(x in s for x in ("Search brief", "exact plan", "version", "source", "independent")),
    "search review criteria": all(x in s.lower() for x in ("sourcing", "relevance", "coverage", "feasibility", "conflicts", "gaps", "confidence", "limitations")),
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
    "operational interrupts": all(x in s for x in ("operational interrupt", "needs_orchestro", "missing worker", "missing authority", "unsafe", "fabricate", "Material replanning")),
    "interrupt handling": has(r"blocked or `needs_orchestro` statuses,\s*missing worker,\s*missing authority and unsafe conditions are operational interrupts,\s*not model transitions:\s*stop affected work,\s*report to the invoking agent,\s*and never fabricate a model transition"),
    "material replanning handoff": has(r"material replanning:\s*stop and return to the caller for direction"),
    "installer model reference": "ForgeReviewPolicy.tla" in i and "search` → `plan" not in i,
}
checks = evaluate(s)
for name, passed in checks.items():
    print(("PASS: " if passed else "FAIL: ") + name)
mutations = [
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
for name, expected, before, after in mutations:
    if before and s.count(before) != 1:
        raise SystemExit("FAIL: mutation anchor is missing or ambiguous: " + name)
    mutated = s.replace(before, after, 1) if before else s + after
    path = t / ("mutant-" + name.replace(" ", "-") + ".md")
    path.write_text(mutated)
    results = evaluate(path.read_text())
    failed = [key for key, passed in results.items() if not passed]
    caught = failed == [expected]
    print(("PASS: " if caught else "FAIL: ") + "mutant " + name +
          (" rejected by " if caught else " expected only " + expected + "; actual failures: ") +
          (expected if caught else repr(failed)))
    mutants_ok &= caught
if not all(checks.values()) or not mutants_ok: sys.exit(1)
PY
printf 'y\n' | HOME="$T/home" sh "$ROOT/install.sh" > "$T/install.out"
for ext in tla cfg; do
  cmp "$ROOT/skills/forge/ForgeReviewPolicy.$ext" "$T/home/.config/opencode/skills/forge/ForgeReviewPolicy.$ext"
done
echo 'PASS: actual model and cfg installed byte-identically'
