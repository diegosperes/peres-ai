#!/bin/sh
# Run with TMPDIR and writable caches inside the invoking task's owned child.
# The rubric below requires human inspection; it does not prove agent behavior.
set -u

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P) || exit 1
runner=$repo/skills/go-taste/run.sh
config=$repo/skills/go-taste/golangci.yml
skill=$repo/skills/go-taste/SKILL.md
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

cat > "$work/bin/golangci-lint" <<'FAKE'
#!/bin/sh
printf 'call\n' >> "$CAPTURE"
pwd -P >> "$CAPTURE"
for arg do printf '<%s>\n' "$arg" >> "$CAPTURE"; done
if [ "${FAKE_FAIL:-0}" = 1 ]; then
    echo 'controlled linter failure: denied network/cache' >&2
    exit 37
fi
FAKE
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
PATH="$work/empty-bin" /bin/sh "$runner" "$work/module one" > "$work/missing.out" 2>&1
status=$?
[ "$status" -ne 0 ] && pass "missing linter fails (exit $status)" || fail "missing linter succeeded"

echo "MANUAL INSTRUCTION RUBRIC: inspect $repo/agents/build.contract.yaml and $skill."
echo "  Direct and Forge; after changes/before completion; preserve assigned checks; no Go changes = not applicable."
echo "  Preflight authorization, target/interface, exact candidate version, network/cache/other writes; unsupported/missing/unsafe = blocked or unverified, never success."
echo "  Identify two affected modules separately; moved/deleted old and new paths; ambiguous modules and partial coverage; generated files, tags and platform limitations; no scope broadening."
echo "  Per target report exact command, version, status, diagnostics, scope and limitations; failed/nonexecuted checks remain failed/blocked."
echo "  HUMAN JUDGMENT REQUIRED: text inspection is not evidence that an agent follows the instructions."
if [ ! -f "$skill" ]; then fail "skill instructions missing for rubric"; fi

# The minimal runner delegates version and safety decisions to Build; unsupported
# versions and unsafe preflight must be judged using the instruction rubric.
echo "UNVERIFIED: unsupported-version and unsafe-side-effect preflight require human instruction review, not runner enforcement."

real=$(PATH=${PATH#"$work/bin:"} command -v golangci-lint || :)
if [ -z "$real" ]; then
    fail "BLOCKED: real golangci-lint missing"; exit 1
fi
"$real" version > "$work/version.out" 2>&1
status=$?
cat "$work/version.out"
if [ "$status" -ne 0 ] || ! grep -Eq 'version v2\.1\.6([[:space:]]|$)' "$work/version.out"; then
    fail "BLOCKED: real linter is not supported v2.1.6 (exit $status)"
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
sys.exit(0 if [item["name"] for item in enabled] == ["nolintlint"] else 1)
' "$work/linters.json"; then
    pass "real selection enables only nolintlint"
else
    fail "real enabled-linter selection is not exactly nolintlint"
fi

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
