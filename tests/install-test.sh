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
  - >-
    Changed Go formatting protocol: For direct and Forge work, capture a
    trustworthy task-start baseline before any task edits, including staged,
    unstaged and untracked content and old and new rename paths, and continuously
    record actual task writes. Before formatting and affected-module lint,
    reconcile baseline and write record with current staged, unstaged and
    untracked changes. Git status alone is not a trustworthy task-owned list;
    never infer attribution of prior changes or others' writes. A missing or
    inadequate baseline or write record cannot be recreated after edits. Block
    before formatting if baseline, ownership, attribution or reconciliation is
    insufficient. With no Go changes, report formatting and lint separately as
    not applicable; deletion-only is still a Go change.
  - >-
    Select only existing, individually whole-file-owned, task-changed .go
    regular files. Include generated files only if explicitly owned and changed;
    report generated-file limitations and never regenerate. For renames format
    only the eligible existing new path, report the deleted old path and retain
    old and new module discovery for lint. Report deletions without formatting;
    lint affected old modules when discoverable and authorized. Identify nested
    modules independently.
  - >-
    Validate individual absolute paths, containment and ownership, regular-file
    identity and symlink-free path components. Reject symlinks, hard links,
    ambiguous aliases and unsafe concurrent changes; revalidate identity and
    authorization immediately before each write, blocking and reporting inability
    to prove safety. Preserve spaces, newlines and leading dashes as individual
    quoted arguments; do not parse newline-delimited filenames or use unquoted
    expansions. Never target directories, globs or recursive paths.
  - >-
    Verify task-compatible local Go and gofmt versions, availability, command
    interface, permissions and every authorized side effect. Before any write,
    run gofmt -s separately on every selected absolute file, safely capturing
    each candidate in owned temporary storage. This non-writing precheck is not
    a formatting-clean test. Compare every candidate with the original baseline
    and recorded task edits, including prior staged, unstaged and untracked user
    content. Record affirmative evidence that all pre-existing user changes are
    preserved; whole-file ownership, diff hunks and alignment boundaries alone
    do not generally prove preservation. Otherwise block before any formatter
    write unless the requester separately and explicitly authorizes the
    identified alterations to pre-existing content; never infer authorization
    from ownership. A fixture authorization is not real authorization. If any
    precheck fails or any candidate lacks evidence or authorization, stop before
    all formatter writes.
  - >-
    Only after every precheck succeeds, run gofmt -s -w separately on each
    validated absolute individual file, revalidating identity, authorization,
    input and candidate immediately before each write; block on change or
    uncertainty. Never use --fix. If a write fails or a target changes, stop;
    earlier writes and even the failing target may be partial. Never automatically
    roll back. Report exact attempted, completed and unattempted paths, commands,
    version, exit statuses, diagnostics, preservation evidence or explicit
    authorization, and possible partial writes for inspection. Prechecks do not
    make later writes atomic. After successful formatting run the existing
    separately authorized module lint gate unchanged. Retain its diagnostic,
    suppression, plugin, per-target reporting, non-execution and coverage
    requirements. If any step is blocked, report it and do not claim completion.
  - >-
    For both direct and Forge-dispatched work, identify changed Go source and
    each affected module within the authorized scope. After changes and before
    completion, invoke the go-taste runner once per affected module, in
    addition to supplied pre-execution verification and focused checks. If there
    are no Go source changes, report this step as not applicable, not passed.
  - >-
    Locate the installed skill via skills/go-taste/SKILL.md and invoke
    sh <installed-skill>/run.sh <module> for each authorized module. Before each
    run, check authorization and safety for the target, command interface, tool
    availability and version, and all network, cache, and other write side
    effects. Only a go-taste v2.1.6 binary with the commentlint
    plugin is a candidate; verify its identity, provenance, plugin loading and
    real diagnostics. A matching version alone does not guarantee success.
    Never fall back to stock golangci-lint. No unauthorized writes or downloads
    and no silent broadening of scope. If the binary or plugin is unavailable,
    unsupported, unsafe, or unauthorized, do not run it; report blocked or
    unverified rather than claiming success.
  - >-
    For moved or deleted Go paths, use old and new module context where
    available; report affected paths and ambiguity when modules cannot be
    discovered. Report limitations involving generated code, build tags, and
    platform-specific packages. Do not assume a root invocation covers nested
    modules. Incomplete coverage is blocked or unverified, never full coverage.
  - >-
    For each target report the exact executed command, tool version, exit status,
    relevant diagnostics, scope, and limitations. Record non-execution and its
    reason. Report a nonzero exit as a failed invocation. Report zero configured
    user-facing rules separately from the observed exit and any observed
    internal typecheck; a zero exit does not establish a clean project or passed
    lint rules.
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
  for specialist in style test-cases principles smells-refactoring design-patterns; do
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
    go-taste-fresh|go-taste-agent|go-taste-contract|go-taste-skill)
      cp -R "$ROOT/skills/go-taste" "$T/repo/skills/go-taste"
      put "$D/agents/unrelated.md" UNRELATED_AGENT
      put "$D/skills/unrelated/custom.txt" UNRELATED_SKILL
      put "$D/skills/go-lint/custom.txt" STALE_GO_LINT
      case "$MIGRATION_CASE" in
        go-taste-agent) target="$D/agents/build.md"; put "$target" CUSTOM_BUILD_AGENT ;;
        go-taste-contract) target="$D/agents/build.contract.yaml"; put "$target" CUSTOM_BUILD_CONTRACT ;;
        go-taste-skill) target="$D/skills/go-taste"; put "$target/custom.txt" CUSTOM_GO_SKILL ;;
      esac
      run y || fail 'go-taste installation failed'
      contains "$D/agents/unrelated.md" UNRELATED_AGENT && contains "$D/skills/unrelated/custom.txt" UNRELATED_SKILL || fail 'unrelated customization changed'
      contains "$D/skills/go-lint/custom.txt" STALE_GO_LINT || fail 'old go-lint installation changed'
      if [ "$MIGRATION_CASE" = go-taste-fresh ]; then
        for file in SKILL.md run.sh golangci.yml .custom-gcl.yml commentlint/go.mod commentlint/go.sum commentlint/analyzer.go commentlint/analyzer_test.go commentlint/plugin.go commentlint/plugin_test.go commentlint/testdata/src/a/a.go; do
          cmp -s "$ROOT/skills/go-taste/$file" "$D/skills/go-taste/$file" || fail "go-taste file differs: $file"
        done
        (cd "$ROOT/skills/go-taste" && find . -type f -print | LC_ALL=C sort) > "$T/source-files"
        (cd "$D/skills/go-taste" && find . -type f -print | LC_ALL=C sort) > "$T/installed-files"
        cmp -s "$T/source-files" "$T/installed-files" || fail 'installed skill file tree differs'
        while IFS= read -r file; do
          cmp -s "$ROOT/skills/go-taste/$file" "$D/skills/go-taste/$file" || fail "installed skill content differs: $file"
        done < "$T/source-files"
        mkdir -p "$T/bin" "$T/module with spaces" "$T/caller with spaces"
        cat > "$T/bin/go-taste" <<'STUB'
#!/bin/sh
pwd -P > "$CAPTURE/cwd"
printf '%s\n' "$@" > "$CAPTURE/args"
STUB
        chmod +x "$T/bin/go-taste"
        (cd "$T/caller with spaces"; PATH="$T/bin:/usr/bin:/bin" CAPTURE="$T" sh "$D/skills/go-taste/run.sh" "$T/module with spaces") >"$T/runner-out" 2>&1 || fail 'installed runner failed'
        printf '%s\n' "$T/module with spaces" > "$T/expected-cwd"
        printf '%s\n' run --config "$D/skills/go-taste/golangci.yml" ./... > "$T/expected-args"
        cmp -s "$T/expected-cwd" "$T/cwd" && cmp -s "$T/expected-args" "$T/args" || fail 'installed runner cwd or config arguments differ'
      else
        case "$MIGRATION_CASE" in
          go-taste-agent) contains "$target" CUSTOM_BUILD_AGENT || fail 'Build agent changed'; expected="Skipped existing agent file: $target" ;;
          go-taste-contract) contains "$target" CUSTOM_BUILD_CONTRACT || fail 'Build contract changed'; expected="Skipped existing Build contract: $target" ;;
          go-taste-skill)
            contains "$target/custom.txt" CUSTOM_GO_SKILL || fail 'go-taste customization changed'
            [ "$(find "$target" -mindepth 1 -print)" = "$target/custom.txt" ] || fail 'populated skipped go-taste skill'
            expected="Skipped existing skill directory: $target" ;;
        esac
        grep -Fq "$expected" "$T/out" || fail 'exact skipped go-taste activation artifact not reported'
        grep -Fq 'INCOMPLETE: go-taste activation may be incomplete' "$T/out" || fail 'go-taste incomplete activation warning missing'
      fi
      ;;
    general-fresh|general-skip)
      # Use the actual bundled files in an otherwise synthetic source tree.
      # Missing source files or a copy that omits one must fail this case.
      : > "$T/out"
      for relative in general-preferences.md style/general-preferences.md test-cases/general-preferences.md principles/general-preferences.md smells-refactoring/general-preferences.md design-patterns/general-preferences.md; do
        [ -f "$ROOT/skills/review-code/$relative" ] || fail "missing bundled general guidance: $relative"
        cp "$ROOT/skills/review-code/$relative" "$T/repo/skills/review-code/$relative"
      done
      if [ "$MIGRATION_CASE" = general-skip ]; then
        put "$D/skills/review-code/SKILL.md" EXISTING_SKILL
        put "$D/skills/review-code/style/general-preferences.md" EXISTING_GENERAL
        put "$P/shared.md" PERSONAL_SHARED
        put "$P/specialists/style.md" PERSONAL_STYLE
      fi
      run y || fail 'general guidance installation failed'
      if [ "$MIGRATION_CASE" = general-fresh ]; then
        for relative in general-preferences.md style/general-preferences.md test-cases/general-preferences.md principles/general-preferences.md smells-refactoring/general-preferences.md design-patterns/general-preferences.md; do
          cmp -s "$ROOT/skills/review-code/$relative" "$D/skills/review-code/$relative" || fail "bundled general guidance not copied: $relative"
        done
      else
        contains "$D/skills/review-code/SKILL.md" EXISTING_SKILL || fail 'existing skill changed'
        contains "$D/skills/review-code/style/general-preferences.md" EXISTING_GENERAL || fail 'existing general guidance changed'
        for relative in general-preferences.md test-cases/general-preferences.md principles/general-preferences.md smells-refactoring/general-preferences.md design-patterns/general-preferences.md; do
          [ ! -e "$D/skills/review-code/$relative" ] || fail "general guidance added to skipped skill: $relative"
        done
        contains "$P/shared.md" PERSONAL_SHARED && contains "$P/specialists/style.md" PERSONAL_STYLE || fail 'personal guidance changed'
        grep -Fq 'Skipped existing skill directory:' "$T/out" && grep -Fq 'INCOMPLETE:' "$T/out" || fail 'skipped review skill not reported incomplete'
      fi
      ;;
    agent-link-interrupt)
      mkdir -p "$D/agents" "$T/bin"
      put "$D/agents/unrelated.md" UNRELATED_AGENT
      cat > "$T/bin/link" <<'STUB'
#!/bin/sh
/bin/link "$1" "$2" || exit 1
printf '%s\n' "$1" > "$FAULT_MARKER"
kill -KILL "$PPID"
STUB
      chmod +x "$T/bin/link"
      result=0
      (cd "$T/work"; printf 'y\n' | PATH="$T/bin:/usr/bin:/bin" FAULT_MARKER="$T/fault" HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1 || result=$?
      [ -s "$T/fault" ] || fail 'link interruption did not trigger'
      [ "$result" -ne 0 ] || fail 'interrupted installation succeeded'
      staged=$(cat "$T/fault")
      agent="$D/agents/orchestro.md"
      [ -f "$staged" ] && [ -f "$agent" ] || fail 'interruption did not leave both links'
      [ "$(find "$agent" -links +1 -print)" = "$agent" ] || fail 'published agent is not hardlinked'
      cmp -s "$agent" "$T/repo/agents/orchestro.md" || fail 'interrupted agent differs'
      run y && fail 'unsafe hardlink accepted on retry'
      grep -Fq "$staged" "$T/out" || fail 'retry omitted exact staging path'
      grep -qi 'preserve' "$T/out" || fail 'retry omitted preservation guidance'
      cmp -s "$agent" "$T/repo/agents/orchestro.md" && [ -f "$staged" ] && contains "$D/agents/unrelated.md" UNRELATED_AGENT || fail 'retry changed files'
      # Simulate informed removal of just the identified staging link.
      rm "$staged"
      rmdir "$(dirname "$staged")"
      run y || fail 'retry after manual recovery failed'
      cmp -s "$agent" "$T/repo/agents/orchestro.md" && contains "$D/agents/unrelated.md" UNRELATED_AGENT || fail 'recovery changed user data'
      ;;
    agent-copy-failure)
      mkdir -p "$D/agents" "$T/bin"
      put "$D/agents/orchestro.md" CUSTOM_AGENT
      put "$D/agents/unrelated.md" UNRELATED_AGENT
      cat > "$T/bin/cp" <<'STUB'
#!/bin/sh
hit=0
for arg do
  [ "$arg" = "$FAULT_SOURCE" ] && hit=1
  last=$arg
done
if [ "$hit" = 1 ]; then
  printf partial > "$last"
  : > "$FAULT_MARKER"
  exit 1
fi
exec /bin/cp "$@"
STUB
      chmod +x "$T/bin/cp"
      result=0
      (cd "$T/work"; printf 'y\n' | PATH="$T/bin:/usr/bin:/bin" FAULT_SOURCE="$T/repo/agents/search.md" FAULT_MARKER="$T/fault" HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1 || result=$?
      [ -f "$T/fault" ] || fail 'agent copy fault did not trigger'
      [ "$result" -ne 0 ] || fail 'agent copy fault succeeded'
      [ ! -e "$D/agents/search.md" ] || fail 'partial agent published'
      [ -z "$(find "$D/agents" -name '.install.*' -print)" ] || fail 'failed agent staging not cleaned'
      contains "$D/agents/orchestro.md" CUSTOM_AGENT && contains "$D/agents/unrelated.md" UNRELATED_AGENT || fail 'preexisting agent changed'
      run y || fail 'agent copy retry failed'
      cmp -s "$T/repo/agents/search.md" "$D/agents/search.md" || fail 'retry did not install complete agent'
      contains "$D/agents/orchestro.md" CUSTOM_AGENT && contains "$D/agents/unrelated.md" UNRELATED_AGENT || fail 'retry changed preexisting agent'
      ;;
    pending|pending-test-cases)
      specialist=style; [ "$MIGRATION_CASE" != pending-test-cases ] || specialist=test-cases
      put "$P/specialists/.migration-$specialist.pending" JOURNAL_SENTINEL
      put "$P/shared.md" SHARED_SENTINEL
      run y && fail 'pending journal accepted'
      grep -qi unresolved "$T/out" || fail 'pending journal not reported unresolved'
      contains "$P/specialists/.migration-$specialist.pending" JOURNAL_SENTINEL || fail 'pending journal changed'
      contains "$P/shared.md" SHARED_SENTINEL || fail 'shared preference changed'
      [ ! -e "$D/agents" ] || fail 'pending journal allowed installation'
      ;;
    custom)
      put "$D/skills/review-code-style/custom.txt" CUSTOM_LEGACY
      put "$D/skills/review-code/custom.txt" CUSTOM_CURRENT
      put "$D/skills/review-code-style/SKILL.md" LEGACY_BUNDLED
      put "$D/skills/review-code/SKILL.md" OLD_BUNDLED
      put "$D/skills/review-code/style/reference.md" OLD_REFERENCE
      run y || fail 'installation with custom files failed'
      contains "$D/skills/review-code-style/custom.txt" CUSTOM_LEGACY || fail 'legacy custom file lost'
      contains "$D/skills/review-code/custom.txt" CUSTOM_CURRENT || fail 'current custom file lost'
      contains "$D/skills/review-code-style/SKILL.md" LEGACY_BUNDLED || fail 'unmatched legacy bundled file changed'
      if cmp -s "$T/repo/skills/review-code/SKILL.md" "$D/skills/review-code/SKILL.md"; then
        cmp -s "$T/repo/skills/review-code/style/reference.md" "$D/skills/review-code/style/reference.md" || fail 'updated skill has stale reference'
      else
        contains "$D/skills/review-code/SKILL.md" OLD_BUNDLED && contains "$D/skills/review-code/style/reference.md" OLD_REFERENCE || fail 'skipped skill bundled files changed'
        grep -qi 'skip' "$T/out" && grep -Fq 'review-code' "$T/out" || fail 'skipped skill not reported'
      fi
      ;;
    skill-copy-failure)
      mkdir -p "$T/bin"
      cat > "$T/bin/cp" <<'STUB'
#!/bin/sh
hit=0
for arg do
  [ "$arg" = "$FAULT_SOURCE" ] && hit=1
  last=$arg
done
if [ "$hit" = 1 ]; then
  mkdir -p "$last"
  printf partial > "$last/partial"
  : > "$FAULT_MARKER"
  exit 1
fi
exec /bin/cp "$@"
STUB
      chmod +x "$T/bin/cp"
      result=0
      (cd "$T/work"; printf 'y\n' | PATH="$T/bin:/usr/bin:/bin" FAULT_SOURCE="$T/repo/skills/review-code" FAULT_MARKER="$T/fault" HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1 || result=$?
      [ -f "$T/fault" ] || fail 'skill copy fault did not trigger'
      [ "$result" -ne 0 ] || fail 'skill copy fault succeeded'
      [ ! -e "$D/skills/review-code" ] || fail 'partial skill published'
      run y || fail 'skill copy retry failed'
      cmp -s "$T/repo/skills/review-code/SKILL.md" "$D/skills/review-code/SKILL.md" || fail 'retry did not install complete skill'
      for source in "$T/repo/skills/review-code"/*/personal-preference.md; do
        relative=${source#"$T/repo/skills/review-code/"}
        cmp -s "$source" "$D/skills/review-code/$relative" || fail "supporting file omitted: $relative"
      done
      [ ! -e "$D/skills/review-code/partial" ] || fail 'partial skill data survived'
      ;;
    *) fail 'unknown migration case' ;;
  esac
  echo "PASS: migration $MIGRATION_CASE"
  exit 0
fi
# The old installer must not run without OS containment. On macOS the sandbox
# allows only fixture writes and denies non-system reads outside the fixture.
if [ "${BASELINE_SANDBOX:-0}" = 1 ]; then
  cat > "$T/profile" <<PROFILE
(version 1)
(deny default)
(allow process*)
(allow sysctl-read)
(allow file-read* (subpath "$T") (subpath "/usr") (subpath "/bin") (subpath "/System") (subpath "/private/etc") (literal "/dev/null") (literal "/dev/urandom"))
(allow file-write* (subpath "$T") (literal "/dev/null"))
PROFILE
  (cd "$T/work"; printf 'n\n' | HOME="$T/home" sandbox-exec -f "$T/profile" /bin/sh "$T/repo/install.sh") >"$T/out" 2>&1 || :
  grep -qi 'custom files' "$T/out" || fail 'decline must explain preservation of custom files before confirmation'
  exit 0
fi
status=0
for case_name in agent-link-interrupt agent-copy-failure pending pending-test-cases custom skill-copy-failure general-fresh general-skip go-taste-fresh go-taste-agent go-taste-contract go-taste-skill; do
  MIGRATION_CASE="$case_name" sh "$ROOT/tests/install-test.sh" || status=1
done
(
run n || :
grep -qi 'custom files' "$T/out" || fail 'warning must mention custom files'
grep -qi 'personal preferences' "$T/out" || fail 'warning must mention personal preferences'
grep -qi 'existing agent files.*skipped' "$T/out" || fail 'pre-confirmation agent preservation disclosure missing'
grep -Fq 'space skill' "$T/out" || fail 'dynamic skill must be listed'
[ ! -e "$T/home/.config" ] || fail 'decline changed home'
(cd "$T/work"; HOME="$T/home" sh "$T/repo/install.sh" </dev/null) >"$T/out" 2>&1 || :
[ ! -e "$T/home/.config" ] || fail 'EOF changed home'
echo 'PASS: warning, listing, decline and EOF'
D="$T/home/.config/opencode"
mkdir -p "$D/agents" "$D/skills/space skill/nested" "$D/skills/unrelated" "$D/review-code/specialists"
printf old > "$D/agents/orchestro.md"
printf custom > "$D/skills/space skill/custom"
printf custom > "$D/skills/space skill/personal-preference.md"
printf nested-custom > "$D/skills/space skill/nested/personal-preference.md"
printf shared-custom > "$D/review-code/shared.md"
printf specialist-custom > "$D/review-code/specialists/style.md"
printf old-bundled > "$D/skills/space skill/SKILL.md"
printf keep > "$D/agents/unrelated.md"
printf keep > "$D/skills/unrelated/keep"
run y || fail 'confirmed installation failed'
[ "$(cat "$D/agents/orchestro.md")" = old ] || fail 'existing agent customization lost'
grep -Fq "Skipped existing agent file: $D/agents/orchestro.md" "$T/out" || fail 'skipped agent not reported'
for a in search plan review build; do cmp "$T/repo/agents/$a.md" "$D/agents/$a.md" || fail "agent $a differs"; done
[ "$(cat "$D/agents/search.contract.yaml")" = "$(cat "$T/repo/agents/search.contract.yaml")" ] || fail 'Search contract differs'
grep -Fq "search.contract.yaml" "$T/out" || fail 'Search contract not reported'
[ "$(cat "$D/agents/review.contract.yaml")" = "$(cat "$T/repo/agents/review.contract.yaml")" ] || fail 'Review contract differs'
grep -Fq "review.contract.yaml" "$T/out" || fail 'Review contract not reported'
[ "$(cat "$D/agents/build.contract.yaml")" = "$(cat "$T/repo/agents/build.contract.yaml")" ] || fail 'Build contract differs'
grep -Fq "build.contract.yaml" "$T/out" || fail 'Build contract not reported'
[ "$(cat "$D/agents/plan.contract.yaml")" = "$(cat "$T/repo/agents/plan.contract.yaml")" ] || fail 'Plan contract differs'
grep -Fq "plan.contract.yaml" "$T/out" || fail 'Plan contract not reported'
[ "$(cat "$D/skills/space skill/personal-preference.md")" = custom ] || fail 'custom preference lost'
[ "$(cat "$D/skills/space skill/nested/personal-preference.md")" = nested-custom ] || fail 'nested custom preference lost'
[ "$(cat "$D/review-code/shared.md")" = shared-custom ] && [ "$(cat "$D/review-code/specialists/style.md")" = specialist-custom ] || fail 'external preferences changed'
cmp "$T/repo/skills/fresh/nested/personal-preference.md" "$D/skills/fresh/nested/personal-preference.md" || fail 'nested source file not copied'
[ "$(cat "$D/skills/space skill/custom")" = custom ] || fail 'custom file lost'
if ! cmp -s "$T/repo/skills/space skill/SKILL.md" "$D/skills/space skill/SKILL.md"; then
  [ "$(cat "$D/skills/space skill/SKILL.md")" = old-bundled ] || fail 'skipped bundled skill changed'
  grep -qi skip "$T/out" && grep -Fq 'space skill' "$T/out" || fail 'skipped custom skill not reported'
fi
[ "$(cat "$D/agents/unrelated.md")" = keep ] && [ "$(cat "$D/skills/unrelated/keep")" = keep ] || fail 'unrelated files changed'
echo 'PASS: installation and custom file preservation'
printf custom-contract > "$D/agents/search.contract.yaml"
run y || fail 'installation with existing Search contract failed'
[ "$(cat "$D/agents/search.contract.yaml")" = custom-contract ] || fail 'existing Search contract changed'
grep -Fq "Skipped existing Search contract: $D/agents/search.contract.yaml" "$T/out" || fail 'existing Search contract not reported'
printf custom-review-contract > "$D/agents/review.contract.yaml"
run y || fail 'installation with existing Review contract failed'
[ "$(cat "$D/agents/review.contract.yaml")" = custom-review-contract ] || fail 'existing Review contract changed'
grep -Fq "Skipped existing Review contract: $D/agents/review.contract.yaml" "$T/out" || fail 'existing Review contract not reported'
printf custom-build-contract > "$D/agents/build.contract.yaml"
run y || fail 'installation with existing Build contract failed'
[ "$(cat "$D/agents/build.contract.yaml")" = custom-build-contract ] || fail 'existing Build contract changed'
grep -Fq "Skipped existing Build contract: $D/agents/build.contract.yaml" "$T/out" || fail 'existing Build contract not reported'
printf custom-plan-contract > "$D/agents/plan.contract.yaml"
run y || fail 'installation with existing Plan contract failed'
[ "$(cat "$D/agents/plan.contract.yaml")" = custom-plan-contract ] || fail 'existing Plan contract changed'
grep -Fq "Skipped existing Plan contract: $D/agents/plan.contract.yaml" "$T/out" || fail 'existing Plan contract not reported'
rm "$D/agents/search.md"; ln -s "$T/outside" "$D/agents/search.md"
run y && fail 'symlink accepted'
[ -L "$D/agents/search.md" ] || fail 'symlink mutated'
rm "$D/agents/search.md"; printf hard > "$T/hard"; ln "$T/hard" "$D/agents/search.md"
run y && fail 'hard link accepted'
[ "$(cat "$T/hard")" = hard ] || fail 'hard link changed'
rm "$D/agents/search.md"
ln -s "$T/outside" "$D/skills/space skill/link"
run y && fail 'nested destination symlink accepted'
rm "$D/skills/space skill/link"
ln -s "$T/outside" "$T/repo/skills/space skill/link"
run y && fail 'source symlink accepted'
rm "$T/repo/skills/space skill/link"
mkfifo "$D/skills/space skill/fifo"
run y && fail 'nested destination special file accepted'
[ -p "$D/skills/space skill/fifo" ] || fail 'special file mutated'
rm "$D/skills/space skill/fifo"
echo 'PASS: unsafe symlinks and hard links rejected'
mkdir -p "$T/repo/.config/opencode"
(cd "$T/work"; printf 'y\n' | HOME="$T/repo" sh "$T/repo/install.sh") >"$T/out" 2>&1 && fail 'overlap accepted'
[ ! -e "$T/repo/.config/opencode/agents" ] || fail 'overlap mutated destination'
echo 'PASS: overlap rejected before mutation'
mkdir -p "$T/bin" "$T/partial"
cat > "$T/bin/cp" <<'STUB'
#!/bin/sh
case "$*" in *search.md*) exit 1;; esac
exec /bin/cp "$@"
STUB
chmod +x "$T/bin/cp"
(cd "$T/work"; printf 'y\n' | PATH="$T/bin:/usr/bin:/bin" HOME="$T/partial" sh "$T/repo/install.sh") >"$T/out" 2>&1 && fail 'copy failure accepted'
grep -qi completed "$T/out" && grep -qi failed "$T/out" && grep -qi unattempted "$T/out" || fail 'partial failure report missing categories'
[ -f "$T/partial/.config/opencode/agents/orchestro.md" ] && [ ! -e "$T/partial/.config/opencode/agents/plan.md" ] || fail 'partial failure did not stop'
echo 'PASS: partial failure stops and reports status'
) || status=1
exit "$status"
