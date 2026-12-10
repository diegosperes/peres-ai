#!/bin/sh
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd -P)
T=$(mktemp -d "${TMPDIR:-/tmp}/peres-install-test.XXXXXX")
T=$(CDPATH= cd "$T" && pwd -P)
trap 'rm -rf "$T"' EXIT HUP INT TERM
mkdir -p "$T/repo/agents" "$T/repo/skills/space skill" "$T/home" "$T/work"
cp "$ROOT/install.sh" "$T/repo/install.sh"
for a in orchestro search plan review build; do printf 'new %s\n' "$a" > "$T/repo/agents/$a.md"; done
printf 'skill\n' > "$T/repo/skills/space skill/SKILL.md"
printf 'repository preference\n' > "$T/repo/skills/space skill/personal-preference.md"
run() {
  (cd "$T/work"; printf '%s\n' "$1" | HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1
}
fail() { echo "FAIL: $*"; cat "$T/out"; exit 1; }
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
  grep -qi 'custom files' "$T/out" || fail 'decline must explain deletion of custom files before confirmation'
  exit 0
fi
run n || :
grep -qi 'custom files' "$T/out" || fail 'warning must mention custom files'
grep -qi 'personal preferences' "$T/out" || fail 'warning must mention personal preferences'
grep -Fq 'space skill' "$T/out" || fail 'dynamic skill must be listed'
[ ! -e "$T/home/.config" ] || fail 'decline changed home'
(cd "$T/work"; HOME="$T/home" sh "$T/repo/install.sh" </dev/null) >"$T/out" 2>&1 || :
[ ! -e "$T/home/.config" ] || fail 'EOF changed home'
echo 'PASS: warning, listing, decline and EOF'
D="$T/home/.config/opencode"
mkdir -p "$D/agents" "$D/skills/space skill" "$D/skills/unrelated"
printf old > "$D/agents/orchestro.md"
printf custom > "$D/skills/space skill/custom"
printf custom > "$D/skills/space skill/personal-preference.md"
printf keep > "$D/agents/unrelated.md"
printf keep > "$D/skills/unrelated/keep"
run y || fail 'confirmed installation failed'
for a in orchestro search plan review build; do cmp "$T/repo/agents/$a.md" "$D/agents/$a.md" || fail "agent $a differs"; done
cmp "$T/repo/skills/space skill/personal-preference.md" "$D/skills/space skill/personal-preference.md" || fail 'repository preference not copied'
[ ! -e "$D/skills/space skill/custom" ] || fail 'custom file survived replacement'
[ "$(cat "$D/agents/unrelated.md")" = keep ] && [ "$(cat "$D/skills/unrelated/keep")" = keep ] || fail 'unrelated files changed'
echo 'PASS: exact replacement and unrelated preservation'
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
