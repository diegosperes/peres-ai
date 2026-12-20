#!/bin/sh
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd -P)
T=$(mktemp -d "${TMPDIR:-/tmp}/peres-install-test.XXXXXX")
T=$(CDPATH= cd "$T" && pwd -P)
trap 'rm -rf "$T"' EXIT HUP INT TERM
mkdir -p "$T/repo/agents" "$T/repo/skills/space skill" "$T/repo/skills/fresh/nested" "$T/home" "$T/work"
cp "$ROOT/install.sh" "$T/repo/install.sh"
for a in orchestro search plan review build; do printf 'new %s\n' "$a" > "$T/repo/agents/$a.md"; done
cat > "$T/repo/agents/search.contract.yaml" <<'CONTRACT'
version: 1
agent: search
purpose: test contract
CONTRACT
cat > "$T/repo/agents/review.contract.yaml" <<'CONTRACT'
version: 1
agent: review
purpose: test review contract
CONTRACT
cat > "$T/repo/agents/build.contract.yaml" <<'CONTRACT'
version: 1
agent: build
purpose: test build contract
CONTRACT
cat > "$T/repo/agents/plan.contract.yaml" <<'CONTRACT'
version: 1
agent: plan
purpose: test plan contract
CONTRACT
printf 'skill\n' > "$T/repo/skills/space skill/SKILL.md"
printf 'repository preference\n' > "$T/repo/skills/space skill/personal-preference.md"
printf 'fresh skill\n' > "$T/repo/skills/fresh/SKILL.md"
printf 'nested source data\n' > "$T/repo/skills/fresh/nested/personal-preference.md"
run() {
  (cd "$T/work"; printf '%s\n' "$1" | HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1
}
fail() { echo "FAIL: $*"; cat "$T/out"; exit 1; }
assert_review_contract_line() {
  grep -Fqx "$1" "$ROOT/agents/review.contract.yaml" || fail "Review contract missing: $1"
}
assert_review_contract_line 'version: 1'
assert_review_contract_line 'agent: review'
assert_review_contract_line '  type: review_result'
assert_review_contract_line '    - review_scope'
assert_review_contract_line '    - limitations'
assert_review_contract_line '    - needs_orchestro'
assert_review_contract_line '    - RESTART'
assert_review_contract_line '    - suggestion'
assert_review_contract_line '    low: "70% <= confidence < 80%"'
assert_review_contract_line '    medium: "80% <= confidence < 90%"'
assert_review_contract_line '    high: "90% <= confidence <= 100%"'
assert_review_contract_line '  - final_verdict_cannot_be_determined'
assert_review_contract_line '  - Report exactly one final verdict.'
cat > "$T/build.contract.expected" <<'CONTRACT'
version: 1
agent: build
purpose: Execute authorized work within defined ownership and verification boundaries

inputs:
  required:
    - task_id
    - request
    - scope
    - ownership
    - verification
  optional:
    - evidence

outputs:
  type: build_result
  required:
    - task_id
    - status
    - changed_artifacts
  statuses:
    - complete
    - blocked
    - needs_orchestro

escalate_when:
  - ownership_ambiguous
  - requested_change_exceeds_scope
  - required_dependency_unavailable
  - verification_fails
  - publication_authorization_missing

invariants:
  - Modify only owned artifacts.
  - Preserve unrelated user work.
  - Run the supplied verification where feasible.
  - Never claim an unrun or failed check passed.
  - Do not alter acceptance criteria or ownership.
CONTRACT
cmp -s "$T/build.contract.expected" "$ROOT/agents/build.contract.yaml" || fail 'Build contract differs from approved exact content'
cat > "$T/plan.contract.expected" <<'CONTRACT'
version: 1
agent: plan
purpose: Produce an actionable plan from the request and supplied evidence

inputs:
  required:
    - task_id
    - request
    - scope
  optional:
    - evidence

outputs:
  type: plan_result
  required:
    - task_id
    - status
    - goal
    - evidence_used
    - assumptions
    - tasks
    - risks
    - open_questions
  statuses:
    - complete
    - blocked
    - needs_orchestro

escalate_when:
  - evidence_insufficient
  - scope_ambiguous
  - authorization_missing
  - required_interface_unsupported
  - safe_plan_cannot_be_defined

invariants:
  - Do not modify artifacts.
  - Do not invent facts, locations, interfaces, commands, or behavior.
  - Use only the supplied request, scope, and evidence.
  - Assign exclusive ownership for artifacts.
  - Identify dependencies and verification for each task.
  - Report evidence gaps and assumptions explicitly.
  - Do not claim checks passed.
CONTRACT
cmp -s "$T/plan.contract.expected" "$ROOT/agents/plan.contract.yaml" || fail 'Plan contract differs from approved exact content'
# Each case gets a fresh repository and HOME.
if [ -n "${MIGRATION_CASE:-}" ]; then
  D="$T/home/.config/opencode"
  P="$D/review-code"
  mkdir -p "$T/repo/skills/review-code"
  printf 'new review skill\n' > "$T/repo/skills/review-code/SKILL.md"
  for specialist in style test-cases principle; do
    mkdir -p "$T/repo/skills/review-code/$specialist"
    printf 'new %s reference\n' "$specialist" > "$T/repo/skills/review-code/$specialist/reference.md"
  done
  for directory in "$T/repo/skills/review-code"/*; do
    [ -d "$directory" ] || continue
    printf 'source data\n' > "$directory/personal-preference.md"
  done
  put() { mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" > "$1"; }
  contains() { [ -f "$1" ] && grep -Fq "$2" "$1"; }
  case "$MIGRATION_CASE" in
    cancel-*)
      input=${MIGRATION_CASE#cancel-}
      if [ "$input" != fresh ]; then
        put "$D/agents/orchestro.md" OLD_AGENT
        put "$D/agents/search.contract.yaml" OLD_CONTRACT
        put "$D/skills/space skill/SKILL.md" OLD_SKILL
        put "$D/skills/space skill/extra" EXTRA
        cp -R "$T/home" "$T/before"
      fi
      case "$input" in
        eof|fresh) (cd "$T/work"; HOME="$T/home" sh "$T/repo/install.sh" </dev/null) >"$T/out" 2>&1 ;;
        empty) run '' ;;
        no) run n ;;
        other) run maybe ;;
      esac
      if [ "$input" = fresh ]; then
        [ ! -e "$T/home/.config" ] || fail 'cancellation created destination'
      else
        diff -r "$T/before" "$T/home" || fail "cancellation changed existing home: $input"
      fi
      grep -qi cancel "$T/out" || fail 'cancellation not reported'
      ;;
    confirmation-warning)
      run y || fail 'confirmed installation failed'
      grep -qi 'agent and contract files.*overwritten' "$T/out" || fail 'agent and contract overwrite warning missing'
      grep -qi 'skill directories.*entirely replaced' "$T/out" || fail 'skill directory replacement warning missing'
      grep -qi 'extra files.*lost' "$T/out" || fail 'extra files warning missing'
      grep -qi 'proceed.*y/n' "$T/out" || fail 'yes/no prompt missing'
      ;;
    yes-variants)
      for answer in y Y yes YES YeS yEs; do
        run "$answer" || fail "confirmation failed: $answer"
        cmp -s "$T/repo/agents/orchestro.md" "$D/agents/orchestro.md" || fail "confirmation not accepted: $answer"
        rm "$D/agents/orchestro.md"
      done
      ;;
    direct-replacement)
      for name in orchestro.md search.md plan.md review.md build.md search.contract.yaml review.contract.yaml build.contract.yaml plan.contract.yaml; do
        put "$D/agents/$name" "old $name"
      done
      mkdir -p "$T/repo/skills/space skill/nested/.hidden" "$T/repo/skills/dynamic-extra/.hidden"
      put "$T/repo/skills/space skill/nested/.hidden/data" 'new nested hidden'
      put "$T/repo/skills/dynamic-extra/SKILL.md" 'dynamic skill'
      put "$T/repo/skills/dynamic-extra/.hidden/data" 'dynamic hidden'
      for name in SKILL.md personal-preference.md nested/.hidden/data; do
        put "$D/skills/space skill/$name" "old $name"
      done
      put "$D/skills/space skill/.extra" 'extra hidden'
      put "$D/skills/space skill/nested/extra" 'extra nested'
      put "$D/agents/unrelated.md" unrelated
      put "$D/skills/go-lint/extra" legacy
      put "$P/shared.md" shared
      put "$P/specialists/style.md" specialist
      run y || fail 'direct replacement failed after confirmation'
      for name in orchestro.md search.md plan.md review.md build.md search.contract.yaml review.contract.yaml build.contract.yaml plan.contract.yaml; do
        cmp -s "$T/repo/agents/$name" "$D/agents/$name" || fail "matching agent or contract not replaced: $name"
      done
      for name in SKILL.md personal-preference.md nested/.hidden/data; do
        cmp -s "$T/repo/skills/space skill/$name" "$D/skills/space skill/$name" || fail "matching skill file not replaced: $name"
      done
      cmp -s "$T/repo/skills/dynamic-extra/.hidden/data" "$D/skills/dynamic-extra/.hidden/data" || fail 'dynamic hidden file missing'
      [ ! -e "$D/skills/space skill/.extra" ] && [ ! -e "$D/skills/space skill/nested/extra" ] || fail 'destination-only skill content survived'
      diff -r "$T/repo/skills/space skill" "$D/skills/space skill" || fail 'skill directory differs from source'
      contains "$D/agents/unrelated.md" unrelated && contains "$D/skills/go-lint/extra" legacy && contains "$P/shared.md" shared && contains "$P/specialists/style.md" specialist || fail 'unrelated content changed'
      ;;
    fresh-confirmation)
      run yes || fail 'fresh installation failed after confirmation'
      for name in orchestro.md search.md plan.md review.md build.md search.contract.yaml review.contract.yaml build.contract.yaml plan.contract.yaml; do
        cmp -s "$T/repo/agents/$name" "$D/agents/$name" || fail "fresh agent or contract missing: $name"
      done
      for src in "$T/repo"/skills/*; do
        diff -r "$src" "$D/skills/${src##*/}" || fail "fresh skill differs: ${src##*/}"
      done
      ;;
    main-agent-install)
      : > "$T/out"
      cp "$ROOT/agents/main.md" "$ROOT/agents/orchestro.md" "$T/repo/agents/" || fail 'missing bundled Main or Orchestro'
      cp "$ROOT/opencode.template.json" "$T/repo/" || fail 'missing config template'
      run yes || fail 'fresh Main installation failed'
      for name in main.md orchestro.md; do
        cmp -s "$ROOT/agents/$name" "$D/agents/$name" || fail "bundled agent not copied: $name"
      done
      [ ! -e "$D/opencode.json" ] && [ ! -e "$D/opencode.jsonc" ] || fail 'installer created configuration'
      cat > "$T/existing.jsonc" <<'CONFIG'
{
  // Preserve the user's selection when updating the agent files.
  "default_agent": "orchestro",
  "experimental": {"subagent_depth": 3},
}
CONFIG
      cp "$T/existing.jsonc" "$D/opencode.jsonc"
      run yes || fail 'Main upgrade failed'
      cmp -s "$T/existing.jsonc" "$D/opencode.jsonc" && [ ! -e "$D/opencode.json" ] || fail 'installer changed configuration'
      ;;
    forge-fixture)
      fixture=ForgeReviewPolicyFixture.tla
      : > "$T/out"
      [ -f "$ROOT/skills/forge/$fixture" ] || fail "missing bundled Forge fixture: $fixture"
      mkdir -p "$T/repo/skills/forge"
      cp "$ROOT/skills/forge/SKILL.md" "$ROOT/skills/forge/$fixture" "$T/repo/skills/forge/"
      run y || fail 'Forge fixture installation failed'
      cmp -s "$ROOT/skills/forge/$fixture" "$D/skills/forge/$fixture" || fail "bundled Forge fixture not copied byte-for-byte: $fixture"
      ;;
    pending|pending-test-cases)
      specialist=style; [ "$MIGRATION_CASE" != pending-test-cases ] || specialist=test-cases
      put "$P/specialists/.migration-$specialist.pending" JOURNAL_SENTINEL
      put "$P/shared.md" SHARED_SENTINEL
      run y || fail 'pending journal blocked installation'
      contains "$P/specialists/.migration-$specialist.pending" JOURNAL_SENTINEL && contains "$P/shared.md" SHARED_SENTINEL || fail 'external preferences changed'
      cmp -s "$T/repo/agents/orchestro.md" "$D/agents/orchestro.md" || fail 'pending journal prevented installation'
      ;;
    direct-modes)
      put "$D/agents/orchestro.md" old
      put "$D/agents/search.md" old
      put "$D/agents/unrelated.md" unrelated
      chmod 640 "$D/agents/orchestro.md"
      chmod 604 "$D/agents/search.md"
      chmod 600 "$D/agents/unrelated.md"
      run y || fail 'mode fixture installation failed'
      cmp -s "$T/repo/agents/orchestro.md" "$D/agents/orchestro.md" && cmp -s "$T/repo/agents/search.md" "$D/agents/search.md" || fail 'mode fixture files not replaced'
      [ "$(stat -f %Lp "$D/agents/orchestro.md")" = 640 ] && [ "$(stat -f %Lp "$D/agents/search.md")" = 604 ] && [ "$(stat -f %Lp "$D/agents/unrelated.md")" = 600 ] || fail 'destination mode changed'
      contains "$D/agents/unrelated.md" unrelated || fail 'unrelated mode fixture changed'
      ;;
    general-fresh|general-replacement)
      # Use the actual bundled files in an otherwise synthetic source tree.
      # Missing source files or a copy that omits one must fail this case.
      : > "$T/out"
      for relative in general-preferences.md style/general-preferences.md test-cases/general-preferences.md principle/general-preferences.md; do
        [ -f "$ROOT/skills/review-code/$relative" ] || fail "missing bundled general guidance: $relative"
        cp "$ROOT/skills/review-code/$relative" "$T/repo/skills/review-code/$relative"
      done
      if [ "$MIGRATION_CASE" = general-replacement ]; then
        put "$D/skills/review-code/SKILL.md" EXISTING_SKILL
        put "$D/skills/review-code/style/general-preferences.md" EXISTING_GENERAL
        put "$P/shared.md" PERSONAL_SHARED
        put "$P/specialists/style.md" PERSONAL_STYLE
      fi
      run y || fail 'general guidance installation failed'
      for relative in general-preferences.md style/general-preferences.md test-cases/general-preferences.md principle/general-preferences.md; do
        cmp -s "$ROOT/skills/review-code/$relative" "$D/skills/review-code/$relative" || fail "bundled general guidance not copied: $relative"
      done
      if [ "$MIGRATION_CASE" = general-replacement ]; then
        cmp -s "$T/repo/skills/review-code/SKILL.md" "$D/skills/review-code/SKILL.md" || fail 'existing skill not replaced'
        contains "$P/shared.md" PERSONAL_SHARED && contains "$P/specialists/style.md" PERSONAL_STYLE || fail 'external personal guidance changed'
      fi
      ;;
    custom)
      put "$D/skills/review-code-style/custom.txt" CUSTOM_LEGACY
      put "$D/skills/review-code-style/SKILL.md" LEGACY_BUNDLED
      put "$D/skills/review-code/custom.txt" CUSTOM_CURRENT
      put "$D/skills/review-code/SKILL.md" OLD_BUNDLED
      put "$D/skills/review-code/style/reference.md" OLD_REFERENCE
      run y || fail 'installation with custom files failed'
      contains "$D/skills/review-code-style/custom.txt" CUSTOM_LEGACY && contains "$D/skills/review-code-style/SKILL.md" LEGACY_BUNDLED || fail 'unrelated legacy skill changed'
      [ ! -e "$D/skills/review-code/custom.txt" ] || fail 'destination-only file survived'
      diff -r "$T/repo/skills/review-code" "$D/skills/review-code" || fail 'review skill not exactly replaced'
      ;;
    copy-failure)
      mkdir -p "$T/bin"
      put "$D/agents/unrelated.md" UNRELATED_AGENT
      cat > "$T/bin/cp" <<'STUB'
#!/bin/sh
for arg do
  if [ "$arg" = "$FAULT_SOURCE" ]; then exit 1; fi
done
exec /bin/cp "$@"
STUB
      chmod +x "$T/bin/cp"
      (cd "$T/work"; printf 'y\n' | PATH="$T/bin:/usr/bin:/bin" FAULT_SOURCE="$T/repo/agents/search.md" HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1 && fail 'copy failure accepted'
      cmp -s "$T/repo/agents/orchestro.md" "$D/agents/orchestro.md" || fail 'earlier agent not installed'
      [ ! -e "$D/agents/search.contract.yaml" ] && contains "$D/agents/unrelated.md" UNRELATED_AGENT || fail 'failure did not stop or changed unrelated file'
      run y || fail 'copy retry failed'
      cmp -s "$T/repo/agents/search.md" "$D/agents/search.md" || fail 'retry did not install agent'
      ;;
    *) fail 'unknown migration case' ;;
  esac
  echo "PASS: migration $MIGRATION_CASE"
  exit 0
fi
status=0
for case_name in cancel-fresh cancel-eof cancel-no cancel-empty cancel-other confirmation-warning yes-variants direct-replacement fresh-confirmation main-agent-install direct-modes pending pending-test-cases custom copy-failure general-fresh general-replacement forge-fixture; do
  MIGRATION_CASE="$case_name" sh "$ROOT/tests/install-test.sh" || status=1
done
exit "$status"
