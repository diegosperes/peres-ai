#!/bin/sh
# Run with TMPDIR and writable caches inside the invoking task's owned child.
# The rubric below requires human inspection; it does not prove agent behavior.
set -u

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P) || exit 1
runner=$repo/skills/go-taste/run.sh
config=$repo/skills/go-taste/golangci.yml
skill=$repo/skills/go-taste/SKILL.md
builder=$repo/skills/go-taste/.custom-gcl.yml
if [ ! -f "$skill" ] || ! awk '
    NR == 1 { if ($0 != "---") exit 1; next }
    NR == 2 { if ($0 != "name: go-taste") exit 1; next }
    NR == 3 { if ($0 !~ /^description: .+/) exit 1; next }
    NR == 4 { if ($0 != "---") exit 1; next }
    NR == 5 { if ($0 != "") exit 1; next }
    NR == 6 { if ($0 != "sh <installed-skill>/run.sh <module>") exit 1; next }
    index($0, "<module>") && index($0, "module root") && index($0, "containing") && index($0, "go.mod") { definition = 1 }
    END { if (NR < 6 || !definition) exit 1 }
' "$skill"; then
    echo "FAIL: go-taste skill must contain required frontmatter, runner command, and module-root definition" >&2
    exit 1
fi
if [ ! -f "$runner" ] || [ ! -f "$config" ]; then
    echo "FAIL: missing shared runner or bundled config: $runner ; $config" >&2
    exit 1
fi
if [ -z "${TMPDIR:-}" ] || [ ! -d "$TMPDIR" ]; then
    echo "BLOCKED: TMPDIR must name the invoking task's owned temporary directory" >&2
    exit 1
fi
work=$(mktemp -d "${TMPDIR%/}/go-taste-test.XXXXXXXX") || exit 1
echo "Fixture and captures: $work"
failures=0
fail() { echo "FAIL: $*" >&2; failures=$((failures + 1)); }
pass() { echo "PASS: $*"; }
[ -f "$builder" ] && grep -Fxq 'name: go-taste' "$builder" && pass "custom builder output is named go-taste" || fail "custom builder output must be named go-taste"

mkdir -p "$work/bin" "$work/module one" "$work/module two" "$work/caller dir" "$work/empty-bin" "$work/copied skill"
for module in "$work/module one" "$work/module two"; do
    printf 'module example.com/fixture\n\ngo 1.24\n' > "$module/go.mod"
    printf 'package fixture\n\nfunc Answer() int { return 42 }\n' > "$module/fixture.go"
done
snapshot() {
    (cd "$1" && find . -type f -print | LC_ALL=C sort | while IFS= read -r f; do shasum -a 256 "$f"; done)
}
snapshot "$work/module one" > "$work/one.before"
snapshot "$work/module two" > "$work/two.before"

cat > "$work/bin/go-taste" <<'FAKE'
#!/bin/sh
printf 'call\n' >> "$CAPTURE"
pwd -P >> "$CAPTURE"
for arg do printf '<%s>\n' "$arg" >> "$CAPTURE"; done
if [ "${FAKE_FAIL:-0}" = 1 ]; then
    echo 'controlled linter failure: denied network/cache' >&2
    exit 37
fi
FAKE
chmod +x "$work/bin/go-taste"
printf '#!/bin/sh\necho stock-linter-invoked >&2\nexit 98\n' > "$work/bin/golangci-lint"
chmod +x "$work/bin/golangci-lint"
CAPTURE=$work/calls; export CAPTURE
PATH="$work/bin:$PATH"; export PATH
export FAKE_FAIL=0
(
    cd "$work/caller dir" || exit 1
    sh "$runner" "$work/module one" && sh "$runner" "$work/module two"
) > "$work/fake.out" 2>&1
status=$?
printf 'call\n%s\n<run>\n<--config>\n<%s>\n<./...>\ncall\n%s\n<run>\n<--config>\n<%s>\n<./...>\n' \
    "$work/module one" "$config" "$work/module two" "$config" > "$work/expected"
if [ "$status" -eq 0 ] && cmp -s "$work/expected" "$CAPTURE"; then
    pass "one exact invocation per module, absolute config, cwd and arguments"
else
    fail "fake invocations differ (exit $status)"; cat "$work/fake.out"; cat "$CAPTURE" 2>/dev/null || :
fi
snapshot "$work/module one" > "$work/one.after"
snapshot "$work/module two" > "$work/two.after"
if cmp -s "$work/one.before" "$work/one.after" && cmp -s "$work/two.before" "$work/two.after"; then
    pass "fake runs leave fixture files unchanged"
else
    fail "fake runs changed fixture files"
fi

FAKE_FAIL=1; export FAKE_FAIL
sh "$runner" "$work/module one" > "$work/failure.out" 2>&1
status=$?
if [ "$status" -eq 37 ] && grep -Fq 'controlled linter failure: denied network/cache' "$work/failure.out"; then
    pass "nonzero status and network/cache diagnostic propagated"
else
    fail "nonzero status or diagnostic lost (exit $status)"; cat "$work/failure.out"
fi
FAKE_FAIL=0; export FAKE_FAIL
sh "$runner" "$work/nonexistent" > "$work/invalid-target.out" 2>&1
status=$?
[ "$status" -ne 0 ] && pass "invalid target fails" || fail "invalid target succeeded"
sh "$runner" > "$work/no-argument.out" 2>&1
status=$?
[ "$status" -ne 0 ] && pass "missing target fails" || fail "missing target succeeded"
sh "$runner" "$work/module one" "$work/module two" > "$work/extra-argument.out" 2>&1
status=$?
[ "$status" -ne 0 ] && pass "extra target fails" || fail "extra target succeeded"

# A restricted PATH still includes the shell's external utilities, but no linter.
for cmd in dirname; do ln -s "$(command -v "$cmd")" "$work/empty-bin/$cmd"; done
ln -s "$work/bin/golangci-lint" "$work/empty-bin/golangci-lint"
PATH="$work/empty-bin" /bin/sh "$runner" "$work/module one" > "$work/missing.out" 2>&1
status=$?
[ "$status" -ne 0 ] && ! grep -Fq stock-linter-invoked "$work/missing.out" && pass "stock-only PATH fails without fallback (exit $status)" || fail "missing custom linter fell back or succeeded"

echo "MANUAL INSTRUCTION RUBRIC: inspect $repo/agents/build.contract.yaml and $skill."
echo "  Direct and Forge; after changes/before completion; preserve assigned checks; no Go changes = not applicable."
echo "  Preflight authorization, target/interface, exact candidate version, network/cache/other writes; unsupported/missing/unsafe = blocked or unverified, never success."
echo "  Identify two affected modules separately; moved/deleted old and new paths; ambiguous modules and partial coverage; generated files, tags and platform limitations; no scope broadening."
echo "  Per target report exact command, version, status, diagnostics, scope and limitations; failed/nonexecuted checks remain failed/blocked."
echo "  Changed Go formatting protocol: direct and Forge work capture staged, unstaged, untracked and rename baseline before edits and continuously record writes; reconcile, never infer attribution from status, block inadequate evidence; no Go changes makes formatting and lint separately not applicable."
echo "  Select only existing task-changed individually whole-file-owned regular Go files; generated only if owned and changed, report limitations, never regenerate. Report deletions and rename old/new paths; lint affected old/new and nested modules separately."
echo "  Validate absolute individual paths, containment, ownership, regular identity, symlink-free components and no hard links or ambiguous aliases; revalidate immediately before each write and block races. Quote individual arguments including spaces, newlines and leading dashes; no directories, globs or recursion."
echo "  Verify compatible local Go/gofmt, interface, permissions and authorized side effects. Precheck every file separately with non-writing gofmt -s into owned storage, compare candidate to baseline and task edits including prior staged, unstaged and untracked content."
echo "  Require affirmative preservation evidence or separate explicit authorization for identified prior-content alterations; ownership, hunks and alignment alone do not prove preservation. Missing baseline, mixed unsafe content, invalid Go or any failed precheck blocks all writes."
echo "  Only after all prechecks pass, revalidate identity, authorization, input and candidate before each individual gofmt -s -w; no --fix. Stop on changes or failure, no rollback; report attempted, completed, unattempted and possibly partial writes, commands, version, exits, diagnostics and preservation evidence or authorization."
echo "  After successful formatting run the separately authorized unchanged lint gate; report plugin, suppression, coverage, non-execution, side-effect and generated/build-tag/platform limitations without claiming agent behavior."
echo "  HUMAN JUDGMENT REQUIRED: text inspection is not evidence that an agent follows the instructions."
if [ ! -f "$skill" ]; then fail "skill instructions missing for rubric"; fi
if ! grep -Fq 'Changed Go formatting protocol' "$repo/agents/build.contract.yaml" ||
   ! grep -Fq 'Changed Go formatting protocol' "$skill"; then
    fail "Changed Go formatting protocol heading missing from Build contract or go-taste skill"
    exit 1
fi

# The minimal runner delegates version and safety decisions to Build; unsupported
# versions and unsafe preflight must be judged using the instruction rubric.
echo "UNVERIFIED: unsupported-version and unsafe-side-effect preflight require human instruction review, not runner enforcement."

# These fixtures illustrate tool behavior and ordering, not a production
# selector, ownership verifier, alias defense, or agent execution.
if ! command -v gofmt >/dev/null 2>&1 || ! command -v go >/dev/null 2>&1 ||
   ! go version > "$work/fixture-go-version" 2>&1; then
    fail "BLOCKED: local compatible gofmt and Go required"; exit 1
fi
fmt="$work/format fixtures"
mkdir -p "$fmt/nested"
selected="$fmt/-selected file.go"
newline="$fmt/new
line.go"
untouched="$fmt/unselected.go"
nested="$fmt/nested/nested.go"
invalid="$fmt/invalid.go"
mixed="$fmt/mixed.go"
safe="$fmt/safe.go"
grant="$fmt/granted.go"
missing="$fmt/missing.go"
deleted="$fmt/deleted.go"
printf 'package fixture\nfunc f(s []int) []int { return s[:len(s)] }\n' > "$selected"
printf 'package fixture\nfunc g( ) { }\n' > "$newline"
printf 'package fixture\nfunc u( ) { }\n' > "$untouched"
printf 'module example.com/nested\n' > "$fmt/nested/go.mod"
printf 'package fixture\nfunc n( ) { }\n' > "$nested"
printf 'package fixture\nfunc broken( {\n' > "$invalid"
printf 'package fixture\nfunc prior( ) { }\n' > "$mixed"
cp "$mixed" "$work/mixed.baseline"
printf 'func task() {}\n' >> "$mixed"
printf 'func task() {}\n' > "$work/mixed.edit"
printf 'package fixture\n\nfunc prior() {}\n' > "$safe"
cp "$safe" "$work/safe.baseline"
printf 'func task( ) { }\n' >> "$safe"
printf 'func task( ) { }\n' > "$work/safe.edit"
cp "$work/mixed.baseline" "$grant"
cp "$grant" "$work/grant.baseline"
cat "$work/mixed.edit" >> "$grant"
cp "$work/mixed.edit" "$work/grant.edit"
printf 'package fixture\nfunc task( ) { }\n' > "$missing"
printf 'package fixture\nfunc deleted() {}\n' > "$deleted"
rm "$deleted"
for label in selected newline untouched nested mixed safe grant missing; do
    case "$label" in
      selected) file=$selected ;; newline) file=$newline ;; untouched) file=$untouched ;;
      nested) file=$nested ;; mixed) file=$mixed ;; safe) file=$safe ;;
      grant) file=$grant ;; missing) file=$missing ;;
    esac
    cp "$file" "$work/$label.before"
done
printf 'package fixture\n\nfunc f(s []int) []int { return s[:] }\n' > "$work/selected.expected"
printf 'package fixture\n\nfunc g() {}\n' > "$work/newline.expected"
printf 'package fixture\n\nfunc prior() {}\nfunc task()  {}\n' > "$work/safe.expected"
printf 'package fixture\n\nfunc prior() {}\nfunc task()  {}\n' > "$work/grant.expected"

invalid_fixture_case() {
    # This case has its own valid target, so a block ends its entire sequence.
    cp "$selected" "$work/invalid-target.go" || return 1
    cp "$work/invalid-target.go" "$work/invalid-target.before" || return 1
    gofmt -s "$work/invalid-target.go" > "$work/invalid.valid-candidate" || return 1
    : > "$work/invalid.write-gate"
    if ! gofmt -s "$invalid" > "$work/invalid.candidate" 2> "$work/invalid.err"; then
        : > "$work/invalid.blocked"
        cmp -s "$work/invalid-target.go" "$work/invalid-target.before" &&
            : > "$work/invalid.valid-unchanged"
        return 0
    fi
    gofmt -s -w "$work/invalid-target.go"
}

mixed_fixture_case() {
    cat "$work/mixed.baseline" "$work/mixed.edit" > "$work/mixed.reconstructed" || return 1
    gofmt -s "$mixed" > "$work/mixed.candidate" || return 1
    : > "$work/mixed.write-gate"
    # The exact known prior spelling is absent: this candidate alters it.
    if ! cmp -s "$mixed" "$work/mixed.reconstructed" ||
       ! grep -Fq 'func prior( ) { }' "$work/mixed.candidate"; then
        : > "$work/mixed.blocked"
        return 0
    fi
    gofmt -s -w "$mixed"
}

missing_fixture_case() {
    : > "$work/missing.write-gate"
    # Deliberately no pre-edit baseline or continuous write record exists.
    if [ ! -e "$work/missing.baseline" ] || [ ! -e "$work/missing.write-record" ]; then
        : > "$work/missing.blocked"
        return 0
    fi
    gofmt -s -w "$missing"
}

format_fixture_sequence() {
    # All paths here are known fixture children, not arbitrary task paths.
    invalid_fixture_case || return 1
    gofmt -s "$selected" > "$work/selected.candidate" || return 1
    gofmt -s "$newline" > "$work/newline.candidate" || return 1
    cmp -s "$selected" "$work/selected.before" && : > "$work/selected.precheck-unchanged"
    printf '%s\n' "$deleted" > "$work/deleted.report"
    gofmt -s -w "$selected" || return 1
    gofmt -s "$selected" > "$work/selected.second-candidate" || return 1
    gofmt -s -w "$newline" || return 1
    cmp -s "$newline" "$work/newline.candidate" || return 1

    mixed_fixture_case || return 1

    cat "$work/safe.baseline" "$work/safe.edit" > "$work/safe.reconstructed"
    gofmt -s "$safe" > "$work/safe.candidate" || return 1
    # This fixture's complete known prior bytes form the exact candidate prefix.
    if cmp -s "$safe" "$work/safe.reconstructed" &&
       cmp -s "$work/safe.candidate" "$work/safe.expected" &&
       grep -Fxq 'func prior() {}' "$work/safe.candidate" &&
       grep -Fxq 'func task()  {}' "$work/safe.candidate"; then
        : > "$work/safe.preserved"
        gofmt -s -w "$safe" || return 1
        cmp -s "$safe" "$work/safe.candidate" || return 1
    fi

    cat "$work/grant.baseline" "$work/grant.edit" > "$work/grant.reconstructed"
    gofmt -s "$grant" > "$work/grant.candidate" || return 1
    # Simulated grant applies only to this fixture's exact identified alteration.
    if cmp -s "$grant" "$work/grant.reconstructed" &&
       grep -Fxq 'func prior( ) { }' "$work/grant.baseline" &&
       cmp -s "$work/grant.candidate" "$work/grant.expected" &&
       grep -Fxq 'func prior() {}' "$work/grant.candidate"; then
        : > "$work/grant.authorized"
        gofmt -s -w "$grant" || return 1
        cmp -s "$grant" "$work/grant.candidate" || return 1
    fi
    missing_fixture_case || return 1
}
format_fixture_sequence
sequence_status=$?
[ "$sequence_status" -eq 0 ] && pass "fixture sequence completed" ||
    fail "fixture sequence failed (exit $sequence_status)"
if [ -f "$work/selected.candidate" ] && cmp -s "$work/selected.expected" "$work/selected.candidate" &&
   cmp -s "$selected" "$work/selected.candidate" && [ -f "$work/selected.precheck-unchanged" ] &&
   [ -f "$work/selected.second-candidate" ] &&
   cmp -s "$work/selected.candidate" "$work/selected.second-candidate"; then
    pass "fixture simplified non-writing candidate then exact selected write"
else
    fail "fixture simplified candidate or selected write missing"
fi
if cmp -s "$newline" "$work/newline.expected" && cmp -s "$untouched" "$work/untouched.before" &&
   cmp -s "$nested" "$work/nested.before" && [ -f "$work/deleted.report" ] &&
   grep -Fxq "$deleted" "$work/deleted.report"; then
    pass "fixture newline argument, untouched sibling and nested module, deleted path reported"
else
    fail "fixture newline, untouched files or deletion report differs"
fi
if [ -f "$work/invalid.blocked" ] && [ -f "$work/invalid.valid-unchanged" ] &&
   [ -f "$work/invalid.write-gate" ] &&
   cmp -s "$work/invalid-target.go" "$work/invalid-target.before"; then
    pass "fixture invalid precheck blocks all writes"
else
    fail "fixture invalid precheck did not block writes"
fi
if [ -f "$work/mixed.blocked" ] && [ -f "$work/mixed.write-gate" ] &&
   cmp -s "$mixed" "$work/mixed.before"; then
    pass "fixture mixed prior content blocks without authorization"
else
    fail "fixture mixed prior content was not safely blocked"
fi
if cmp -s "$safe" "$work/safe.expected" && [ -f "$work/safe.preserved" ]; then
    pass "fixture known prior content preserved"
else
    fail "fixture known preservation case differs"
fi
if cmp -s "$grant" "$work/grant.expected" && [ -f "$work/grant.authorized" ]; then
    pass "fixture simulated grant covers identified alteration only"
else
    fail "fixture simulated authorization case differs"
fi
if [ -f "$work/missing.blocked" ] && [ -f "$work/missing.write-gate" ] &&
   cmp -s "$missing" "$work/missing.before"; then
    pass "fixture missing pre-edit baseline blocks"
else
    fail "fixture missing baseline was not blocked"
fi

real=$(PATH=${PATH#"$work/bin:"} command -v go-taste || :)
if [ -z "$real" ]; then
    fail "BLOCKED: real go-taste binary missing"; exit 1
fi
"$real" version > "$work/version.out" 2>&1
status=$?
cat "$work/version.out"
if [ "$status" -ne 0 ] || ! grep -Eq 'version v2\.1\.6-custom-gcl([[:space:]]|$)' "$work/version.out"; then
    fail "BLOCKED: real linter is not supported v2.1.6-custom-gcl (exit $status)"
    exit 1
fi
PATH=${PATH#"$work/bin:"}; export PATH
"$real" config verify --config "$config" > "$work/verify.out" 2>&1
status=$?
echo "Real config verify exit: $status"; cat "$work/verify.out"
[ "$status" -eq 0 ] && pass "real config validation" || fail "real config validation blocked or failed"
"$real" linters --json --config "$config" > "$work/linters.json" 2> "$work/linters.err"
status=$?
echo "Real linter selection exit: $status"; cat "$work/linters.err"; cat "$work/linters.json"
if [ "$status" -eq 0 ] && python3 -c '
import json, sys
with open(sys.argv[1]) as f: data = json.load(f)
if not isinstance(data, dict) or "Enabled" not in data:
    sys.exit(2)
enabled = data["Enabled"] or []
expected = {"nolintlint", "commentlint", "gocognit", "gocyclo", "funlen",
            "varnamelen", "dupl", "nestif", "revive", "govet"}
sys.exit(0 if {item["name"] for item in enabled} == expected and len(enabled) == len(expected) else 1)
' "$work/linters.json"; then
    pass "real selection enables exactly requested linters"
else
    fail "BLOCKED: real enabled-linter selection or plugin loading failed"
fi
"$real" formatters --json --config "$config" > "$work/formatters.json" 2> "$work/formatters.err"
status=$?
if [ "$status" -eq 0 ] && python3 -c '
import json, sys
enabled = json.load(open(sys.argv[1]))["Enabled"] or []
sys.exit(0 if [item["name"] for item in enabled] == ["gofmt"] else 1)
' "$work/formatters.json"; then
    pass "real formatter selection enables exactly gofmt"
else
    fail "formatter selection differs (exit $status)"; cat "$work/formatters.err"
fi

# These exercise actual run behavior, not just configuration parsing.
mkdir -p "$work/vet-module"
printf 'module example.com/vet\n\ngo 1.24\n' > "$work/vet-module/go.mod"
cat > "$work/vet-module/fixture.go" <<'GO'
package fixture

import "fmt"

func Print() { fmt.Printf("%d", "wrong") }
GO
sh "$runner" "$work/vet-module" > "$work/vet-printf.out" 2>&1
status=$?
if [ "$status" -eq 1 ] && grep -Fq 'printf:' "$work/vet-printf.out" &&
   grep -Fq '(govet)' "$work/vet-printf.out"; then
    pass "govet default printf analyzer reports malformed format argument"
else
    fail "govet default printf diagnostic missing (exit $status)"; cat "$work/vet-printf.out"
fi

cat > "$work/vet-module/fixture.go" <<'GO'
package fixture

func Dereference(value *int) int {
	if value == nil {
		return *value
	}
	return 0
}
GO
sh "$runner" "$work/vet-module" > "$work/vet-nilness.out" 2>&1
status=$?
if [ "$status" -eq 0 ]; then
    pass "default govet does not enable nilness"
else
    fail "nilness fixture produced an unexpected diagnostic (exit $status)"; cat "$work/vet-nilness.out"
fi
# Prove the same fixture triggers nilness when explicitly enabled in a copy.
awk '/^  settings:$/ { print; print "    govet:"; print "      enable:"; print "        - nilness"; next } { print }' \
    "$config" > "$work/vet-nilness-control.yml"
(cd "$work/vet-module" && "$real" run --config "$work/vet-nilness-control.yml" --enable-only govet ./...) > "$work/vet-nilness-control.out" 2>&1
status=$?
if [ "$status" -eq 1 ] && grep -Fq 'nilness:' "$work/vet-nilness-control.out" &&
   grep -Fq '(govet)' "$work/vet-nilness-control.out"; then
    pass "nilness fixture has an explicitly enabled positive control"
else
    fail "nilness positive control diagnostic missing (exit $status)"; cat "$work/vet-nilness-control.out"
fi

mkdir -p "$work/selected-module"
printf 'module example.com/selected\n\ngo 1.24\n' > "$work/selected-module/go.mod"
printf 'package fixture\nfunc Unformatted( ) { }\n' > "$work/selected-module/fixture.go"
snapshot "$work/selected-module" > "$work/unformatted.before"
sh "$runner" "$work/selected-module" > "$work/gofmt.out" 2>&1
status=$?
snapshot "$work/selected-module" > "$work/unformatted.after"
if [ "$status" -eq 1 ] && grep -Fq '(gofmt)' "$work/gofmt.out" && cmp -s "$work/unformatted.before" "$work/unformatted.after"; then
    pass "gofmt reports unformatted source without rewriting"
else
    fail "gofmt detection or non-rewriting failed (exit $status)"; cat "$work/gofmt.out"
fi

cat > "$work/selected-module/fixture.go" <<'GO'
package fixture

type thing struct{}

func (this thing) One() {}
func (other thing) Two() {}

func bad_name(value bool) int {
	result := 0
	if value {
		result = 1
	} else {
		return 2
	}
	return result
}
GO
sh "$runner" "$work/selected-module" > "$work/revive.out" 2>&1
status=$?
for rule in var-naming receiver-naming early-return; do
    if [ "$status" -eq 1 ] && grep -Fq "$rule:" "$work/revive.out"; then
        pass "revive $rule reports a diagnostic"
    else
        fail "revive $rule diagnostic missing (exit $status)"; cat "$work/revive.out"
    fi
done
printf 'package fixture\n\nfunc Exported() {}\n' > "$work/selected-module/fixture.go"
sh "$runner" "$work/selected-module" > "$work/revive-default.out" 2>&1
status=$?
if [ "$status" -eq 0 ] && ! grep -Fq '(revive)' "$work/revive-default.out"; then
    pass "revive default exported-comment rule is excluded"
else
    fail "unrequested revive default rule reported (exit $status)"; cat "$work/revive-default.out"
fi
awk '/^        - name: var-naming$/ { print "        - name: exported" } { print }' "$config" > "$work/revive-exported-control.yml"
(cd "$work/selected-module" && "$real" run --config "$work/revive-exported-control.yml" ./...) > "$work/revive-exported-control.out" 2>&1
status=$?
if [ "$status" -eq 1 ] && grep -Fq 'exported:' "$work/revive-exported-control.out"; then
    pass "excluded exported rule has a positive-control diagnostic"
else
    fail "exported-rule positive control failed (exit $status)"; cat "$work/revive-exported-control.out"
fi

# Each linter is isolated while retaining its production settings. Flat ifs
# contribute one each to cognitive complexity; cyclomatic complexity starts
# at one and each if adds one.
for linter in gocognit gocyclo; do
    for score in 5 6; do
        module="$work/$linter-$score"
        mkdir -p "$module"
        printf 'module example.com/complexity\n\ngo 1.24\n' > "$module/go.mod"
        if [ "$linter" = gocognit ]; then count=$score; else count=$((score - 1)); fi
        {
            printf 'package fixture\n\nfunc Boundary(value int) int {\n'
            i=0
            while [ "$i" -lt "$count" ]; do
                printf 'if value > %s {\nvalue++\n}\n' "$i"
                i=$((i + 1))
            done
            printf 'return value\n}\n'
        } > "$module/fixture.go"
        gofmt -w "$module/fixture.go"
        (cd "$module" && "$real" run --config "$config" --enable-only "$linter" ./...) > "$work/$linter-$score.out" 2>&1
        status=$?
        if [ "$score" -eq 5 ]; then
            if [ "$status" -eq 0 ] && ! grep -Fq "($linter)" "$work/$linter-$score.out"; then
                pass "$linter score 5 is allowed"
            else
                fail "$linter score 5 should be allowed (exit $status)"; cat "$work/$linter-$score.out"
            fi
        elif [ "$status" -eq 1 ] &&
            grep -Fq "complexity 6 of func \`Boundary\` is high (> 5) ($linter)" "$work/$linter-$score.out" &&
            grep -Fxq '1 issues:' "$work/$linter-$score.out"; then
            pass "$linter score 6 is reported"
        else
            fail "$linter score 6 should be reported (exit $status)"; cat "$work/$linter-$score.out"
        fi
    done
done

# funlen counts lines between the declaration and closing brace, including
# nested braces and blank lines; comment lines are ignored by default.
for size in 15 16; do
    module="$work/funlen-$size"
    mkdir -p "$module"
    printf 'module example.com/funlen\n\ngo 1.24\n' > "$module/go.mod"
    {
        printf 'package fixture\n\nfunc Boundary(value int) int {\n'
        printf 'if value > 0 {\nvalue++\n}\n\n// ignored comment\n'
        i=0
        while [ "$i" -lt 10 ]; do printf 'value++\n'; i=$((i + 1)); done
        [ "$size" -eq 16 ] && printf 'value++\n'
        printf 'return value\n}\n'
    } > "$module/fixture.go"
    (cd "$module" && "$real" run --config "$config" --enable-only funlen ./...) > "$work/funlen-$size.out" 2>&1
    status=$?
    if [ "$size" -eq 15 ] && [ "$status" -eq 0 ]; then
        pass "funlen 15 counted lines are allowed"
    elif [ "$size" -eq 16 ] && [ "$status" -eq 1 ] &&
        grep -Fq "Function 'Boundary' is too long (16 > 15) (funlen)" "$work/funlen-$size.out"; then
        pass "funlen 16 counted lines are reported"
    else
        fail "funlen $size-line boundary differs (exit $status)"; cat "$work/funlen-$size.out"
    fi
done

# Keep the default 40-statement limit independently observable with a compact body.
for count in 40 41; do
    module="$work/funlen-statements-$count"
    mkdir -p "$module"
    printf 'module example.com/statements\n\ngo 1.24\n' > "$module/go.mod"
    {
        printf 'package fixture\n\nfunc Statements(value int) int {\n'
        i=1
        while [ "$i" -lt "$count" ]; do printf 'value++; '; i=$((i + 1)); done
        printf 'return value\n}\n'
    } > "$module/fixture.go"
    (cd "$module" && "$real" run --config "$config" --enable-only funlen ./...) > "$work/funlen-statements-$count.out" 2>&1
    status=$?
    if [ "$count" -eq 40 ] && [ "$status" -eq 0 ]; then
        pass "funlen 40 statements are allowed"
    elif [ "$count" -eq 41 ] && [ "$status" -eq 1 ] &&
        grep -Fq "Function 'Statements' has too many statements (41 > 40) (funlen)" "$work/funlen-statements-$count.out"; then
        pass "funlen 41 statements are reported"
    else
        fail "funlen $count-statement boundary differs (exit $status)"; cat "$work/funlen-statements-$count.out"
    fi
done

# Each nested sibling if contributes one to its outer if's nestif score.
for score in 1 2; do
    module="$work/nestif-$score"
    mkdir -p "$module"
    printf 'module example.com/nestif\n\ngo 1.24\n' > "$module/go.mod"
    {
        printf 'package fixture\n\nfunc Boundary(value int) int {\nif value > 0 {\n'
        i=0
        while [ "$i" -lt "$score" ]; do
            printf 'if value > %s {\nvalue++\n}\n' "$i"
            i=$((i + 1))
        done
        printf '}\nreturn value\n}\n'
    } > "$module/fixture.go"
    (cd "$module" && "$real" run --config "$config" --enable-only nestif ./...) > "$work/nestif-$score.out" 2>&1
    status=$?
    if [ "$score" -eq 1 ] && [ "$status" -eq 0 ]; then
        pass "nestif score 1 is allowed"
    elif [ "$score" -eq 2 ] && [ "$status" -eq 1 ] &&
        grep -Fq 'has complex nested blocks (complexity: 2) (nestif)' "$work/nestif-$score.out"; then
        pass "nestif score 2 is reported"
    else
        fail "nestif score $score boundary differs (exit $status)"; cat "$work/nestif-$score.out"
    fi
done
# A threshold of one confirms that the allowed structure really scores one.
awk '/^  settings:$/ { print; print "    nestif:"; print "      min-complexity: 1"; next }
     /^    nestif:$/ { skip = 1; next }
     skip && /^      min-complexity:/ { skip = 0; next }
     { print }' "$config" > "$work/nestif-one-control.yml"
(cd "$work/nestif-1" && "$real" run --config "$work/nestif-one-control.yml" --enable-only nestif ./...) > "$work/nestif-one-control.out" 2>&1
status=$?
if [ "$status" -eq 1 ] && grep -Fq 'has complex nested blocks (complexity: 1) (nestif)' "$work/nestif-one-control.out"; then
    pass "nestif score 1 positive control"
else
    fail "nestif score 1 positive control differs (exit $status)"; cat "$work/nestif-one-control.out"
fi

# Deliberately exceed the selected complexity, size and duplication limits.
{
    printf 'package fixture\n\nfunc Complex(value int) int {\n'
    i=0
    while [ "$i" -lt 40 ]; do printf 'if value > %s {\n' "$i"; i=$((i + 1)); done
    printf 'value++\n'
    i=0
    while [ "$i" -lt 40 ]; do printf '}\n'; i=$((i + 1)); done
    printf 'return value\n}\n\n'
    for name in First Second; do
        printf 'func %s(value int) int {\n' "$name"
        i=0
        while [ "$i" -lt 100 ]; do printf 'value += %s\n' "$i"; i=$((i + 1)); done
        printf 'return value\n}\n\n'
    done
    printf 'func ShortName(value int) int {\nx := value\n'
    i=0
    while [ "$i" -lt 12 ]; do printf 'value++\n'; i=$((i + 1)); done
    printf 'return x + value\n}\n'
} > "$work/selected-module/fixture.go"
gofmt -w "$work/selected-module/fixture.go"
sh "$runner" "$work/selected-module" > "$work/selected-diagnostics.out" 2>&1
status=$?
for linter in gocognit gocyclo funlen varnamelen dupl nestif; do
    if [ "$status" -eq 1 ] && grep -Fq "($linter)" "$work/selected-diagnostics.out"; then
        pass "$linter reports its targeted fixture"
    else
        fail "$linter diagnostic missing (exit $status)"; cat "$work/selected-diagnostics.out"
    fi
done

# Invalid shared config is tested with an isolated copy, never by editing the
# bundled config or fixture project. Real tool must reject it.
cp "$runner" "$work/copied skill/run.sh"
printf 'version: "2"\nlinters: [invalid\n' > "$work/copied skill/golangci.yml"
sh "$work/copied skill/run.sh" "$work/module one" > "$work/invalid-config.out" 2>&1
status=$?
echo "Invalid bundled config exit: $status"; cat "$work/invalid-config.out"
[ "$status" -ne 0 ] && pass "invalid shared config fails" || fail "invalid shared config succeeded"

sh "$runner" "$work/module one" > "$work/real-no-project.out" 2>&1
plain_status=$?
echo "Real run without project config exit: $plain_status"; cat "$work/real-no-project.out"
snapshot "$work/module one" > "$work/real-plain.after"
cmp -s "$work/one.before" "$work/real-plain.after" && pass "real run leaves plain fixture unchanged" || fail "real run changed plain fixture files"
printf 'this: [is invalid\n' > "$work/module one/.golangci.yml"
snapshot "$work/module one" > "$work/conflict.before"
sh "$runner" "$work/module one" > "$work/real-conflict.out" 2>&1
conflict_status=$?
echo "Real run with conflicting project config exit: $conflict_status"; cat "$work/real-conflict.out"
snapshot "$work/module one" > "$work/conflict.after"
if [ "$plain_status" -eq "$conflict_status" ] && cmp -s "$work/real-no-project.out" "$work/real-conflict.out"; then
    pass "conflicting project config does not alter real outcome"
else
    fail "project config changed real outcome or diagnostics"
fi
cmp -s "$work/conflict.before" "$work/conflict.after" && pass "real run leaves conflicting fixture unchanged" || fail "real run changed fixture files"
if [ "$plain_status" -ne 0 ] || [ "$conflict_status" -ne 0 ]; then
    fail "real invocation failed"
else
    echo "Observed nolintlint invocation exit 0; this is not a clean project."
fi

# Real comment diagnostics, suppression, and source selection are independent.
mkdir -p "$work/comment-module"
printf 'module example.com/comments\n\ngo 1.24\n' > "$work/comment-module/go.mod"
printf 'package fixture\n\n// outside\nfunc F() { s := "// string"; _ = s }\n' > "$work/comment-module/fixture.go"
sh "$runner" "$work/comment-module" > "$work/comment-clean.out" 2>&1
status=$?
[ "$status" -eq 0 ] && pass "outside comment and string produce no finding" || { fail "clean comment fixture failed (exit $status)"; cat "$work/comment-clean.out"; }
printf 'package fixture\n\nfunc F() { /* bad */ }\n' > "$work/comment-module/fixture.go"
sh "$runner" "$work/comment-module" > "$work/comment-bad.out" 2>&1
status=$?
if [ "$status" -eq 1 ] && grep -Fq ':3:12: remove comment from function body; express intent in code (commentlint)' "$work/comment-bad.out"; then
    pass "real plugin reports exact in-body diagnostic"
else
    fail "BLOCKED: real plugin diagnostic missing (exit $status)"; cat "$work/comment-bad.out"
fi
printf 'package fixture\n\nfunc F() { /* bad */ } //nolint:commentlint // reason\n' > "$work/comment-module/fixture.go"
sh "$runner" "$work/comment-module" > "$work/comment-suppressed.out" 2>&1
status=$?
[ "$status" -eq 0 ] && pass "valid directive suppresses same-line finding" || { fail "suppression semantics differ (exit $status)"; cat "$work/comment-suppressed.out"; }
printf 'package fixture\n\nfunc F() {}\n' > "$work/comment-module/fixture.go"
printf '//go:build never\n\npackage fixture\n\nfunc Ignored() { /* bad */ }\n' > "$work/comment-module/ignored.go"
sh "$runner" "$work/comment-module" > "$work/comment-excluded.out" 2>&1
status=$?
[ "$status" -eq 0 ] && pass "unmatched build tag excludes source separately" || { fail "source selection fixture failed (exit $status)"; cat "$work/comment-excluded.out"; }
{
    printf 'package fixture\n\nfunc F() { /* a */ /* b */\n'
    i=0
    while [ "$i" -lt 49 ]; do printf '  /* bad */\n'; i=$((i + 1)); done
    printf '}\n'
} > "$work/comment-module/fixture.go"
sh "$runner" "$work/comment-module" > "$work/comment-many.out" 2>&1
status=$?
if [ "$status" -eq 1 ] && python3 - "$work/comment-many.out" <<'PY'
import re, sys
text = open(sys.argv[1]).read()
found = [(int(a), int(b)) for a, b in re.findall(
    r'fixture\.go:(\d+):(\d+): remove comment from function body; express intent in code \(commentlint\)', text)]
expected = [(3, 12), (3, 20)] + [(line, 3) for line in range(4, 53)]
if sorted(found) != sorted(expected):
    print("expected", expected, "found", found)
    sys.exit(1)
PY
then
    pass "all 51 unsuppressed diagnostics including both same-line positions"
else
    fail "51 exact diagnostics not observed (exit $status)"; cat "$work/comment-many.out"
fi

# Exercise the selected rule against real directives in an isolated fixture.
for directive_case in specific explanation; do
    case "$directive_case" in
        specific) directive='//nolint // reason'; diagnostic='should mention specific linter' ;;
        explanation) directive='//nolint:errcheck'; diagnostic='should provide explanation' ;;
    esac
    printf 'package fixture\n\n%s\nfunc Answer() int { return 42 }\n' "$directive" > "$work/module two/fixture.go"
    sh "$runner" "$work/module two" > "$work/directive-$directive_case.out" 2>&1
    status=$?
    if [ "$status" -ne 0 ] && grep -Fq "$diagnostic" "$work/directive-$directive_case.out"; then
        pass "nolintlint requires $directive_case"
    else
        fail "nolintlint did not require $directive_case (exit $status)"; cat "$work/directive-$directive_case.out"
    fi
done

# Add errcheck only to a fixture copy so unused and used suppressions can be
# distinguished without changing the shared production linter selection.
awk '/^    - nolintlint$/ { print; print "    - errcheck"; next } { print }' \
    "$config" > "$work/with-errcheck.yml"
mkdir -p "$work/directive-module"
printf 'module example.com/directives\n\ngo 1.24\n' > "$work/directive-module/go.mod"
printf 'package fixture\n\n//nolint:errcheck // fixture explanation\nfunc Example() {}\n' > "$work/directive-module/fixture.go"
(cd "$work/directive-module" && "$real" run --config "$work/with-errcheck.yml" ./...) > "$work/unused-directive.out" 2>&1
status=$?
if [ "$status" -ne 0 ] && grep -Fq 'is unused for linter "errcheck"' "$work/unused-directive.out"; then
    pass "unused errcheck directive is reported"
else
    fail "unused errcheck directive was not reported (exit $status)"; cat "$work/unused-directive.out"
fi
printf 'package fixture\n\nimport "os"\n\nfunc Example() { os.Remove("fixture") }\n' > "$work/directive-module/fixture.go"
(cd "$work/directive-module" && "$real" run --config "$work/with-errcheck.yml" ./...) > "$work/errcheck-unsuppressed.out" 2>&1
status=$?
if [ "$status" -ne 0 ] && grep -Fq '(errcheck)' "$work/errcheck-unsuppressed.out"; then
    pass "fixture produces an errcheck diagnostic without suppression"
else
    fail "fixture did not produce an errcheck diagnostic (exit $status)"; cat "$work/errcheck-unsuppressed.out"
fi
printf 'package fixture\n\nimport "os"\n\nfunc Example() { os.Remove("fixture") } //nolint:errcheck // fixture explanation\n' > "$work/directive-module/fixture.go"
(cd "$work/directive-module" && "$real" run --config "$work/with-errcheck.yml" ./...) > "$work/used-directive.out" 2>&1
status=$?
if [ "$status" -eq 0 ]; then
    pass "used errcheck directive is not reported as unused"
else
    fail "used errcheck directive did not pass (exit $status)"; cat "$work/used-directive.out"
fi

echo "Failures: $failures"
[ "$failures" -eq 0 ]
