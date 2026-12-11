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
# Each migration case gets a fresh repository and HOME. The source fixture
# mirrors the current bundled review-code hierarchy, not legacy skill names.
if [ -n "${MIGRATION_CASE:-}" ]; then
  D="$T/home/.config/opencode"
  P="$D/review-code"
  mkdir -p "$T/repo/skills/review-code"
  printf 'new review skill\n' > "$T/repo/skills/review-code/SKILL.md"
  for specialist in style test-cases principles smells-refactoring design-patterns; do
    mkdir -p "$T/repo/skills/review-code/$specialist"
    printf 'new %s reference\n' "$specialist" > "$T/repo/skills/review-code/$specialist/reference.md"
  done
  printf 'REPO_DEFAULT_STYLE\n' > "$T/repo/skills/review-code/style/personal-preference.md"
  printf 'REPO_DEFAULT_TESTS\n' > "$T/repo/skills/review-code/test-cases/personal-preference.md"
  old="$D/skills/review-code-style/personal-preference.md"
  current="$D/skills/review-code/style/personal-preference.md"
  target="$P/specialists/style.md"
  put() { mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" > "$1"; }
  contains() { [ -f "$1" ] && grep -Fq "$2" "$1"; }
  case "$MIGRATION_CASE" in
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
    deletion|decline|absent|no-new|symlink|hardlink|parent-link|special|remove-failure|pending|pending-test-cases)
      for specialist in style test-cases; do
        for f in "$D/skills/review-code-$specialist/personal-preference.md" "$D/skills/review-code/$specialist/personal-preference.md"; do
          put "$f" DELETE_PRIVATE_SENTINEL
        done
      done
      put "$P/shared.md" SHARED_PRIVATE_SENTINEL
      put "$P/specialists/style.md" STYLE_PRIVATE_SENTINEL
      put "$P/specialists/test-cases.md" TEST_PRIVATE_SENTINEL
      for specialist in principles smells-refactoring design-patterns; do
        put "$P/specialists/$specialist.md" "UNCHANGED_$specialist"
        cp "$P/specialists/$specialist.md" "$T/before-$specialist"
      done
      put "$D/skills/review-code/custom.txt" CUSTOM_PRIVATE_SENTINEL
      cp "$P/shared.md" "$T/shared-before"
      cp "$P/specialists/style.md" "$T/style-before"
      cp "$P/specialists/test-cases.md" "$T/tests-before"
      case "$MIGRATION_CASE" in
        decline)
          run n || fail 'decline failed'
          sed '/Proceed? \[y\/N\]/,$d' "$T/out" > "$T/pre-confirmation"
          grep -qi permanent "$T/pre-confirmation" && grep -qi 'no backup' "$T/pre-confirmation" || fail 'permanent deletion without backup not disclosed'
          grep -qi 'lose.*pref' "$T/pre-confirmation" || fail 'old skill preference loss not disclosed'
          for specialist in style test-cases; do
            grep -Fq "$D/skills/review-code-$specialist/personal-preference.md" "$T/pre-confirmation" && grep -Fq "$D/skills/review-code/$specialist/personal-preference.md" "$T/pre-confirmation" || fail 'deletion path not disclosed'
          done
          ;;
        no-new)
          rm "$P/shared.md" "$P/specialists/style.md" "$P/specialists/test-cases.md"
          for specialist in principles smells-refactoring design-patterns; do rm "$P/specialists/$specialist.md"; done
          run y || fail 'installation without new preferences failed'
          [ ! -e "$P/shared.md" ] || fail 'shared preference created'
          for specialist in style test-cases principles smells-refactoring design-patterns; do
            [ ! -e "$P/specialists/$specialist.md" ] || fail 'specialist preference created'
          done
          ! grep -Fq DELETE_PRIVATE_SENTINEL "$T/out" || fail 'private data leaked'
          echo 'PASS: deletion without creating preferences'
          exit 0
          ;;
        absent)
          for specialist in style test-cases; do
            rm "$D/skills/review-code-$specialist/personal-preference.md" "$D/skills/review-code/$specialist/personal-preference.md"
          done
          run y || fail 'missing sources failed'
          run y || fail 'repeat installation failed'
          ;;
        symlink)
          rm "$old"; put "$T/outside" OUTSIDE_SENTINEL; ln -s "$T/outside" "$old"
          run y && fail 'symlink accepted'
          [ -L "$old" ] && contains "$T/outside" OUTSIDE_SENTINEL || fail 'symlink target changed'
          ;;
        hardlink)
          rm "$old"; put "$T/outside" OUTSIDE_SENTINEL; ln "$T/outside" "$old"
          run y && fail 'hardlink accepted'
          contains "$old" OUTSIDE_SENTINEL && contains "$T/outside" OUTSIDE_SENTINEL || fail 'hardlink changed'
          ;;
        parent-link)
          rm "$old"; rmdir "$(dirname "$old")"; mkdir "$T/outside-dir"; put "$T/outside-dir/personal-preference.md" OUTSIDE_SENTINEL
          ln -s "$T/outside-dir" "$(dirname "$old")"
          run y && fail 'parent symlink accepted'
          contains "$T/outside-dir/personal-preference.md" OUTSIDE_SENTINEL || fail 'linked parent target changed'
          ;;
        special)
          rm "$old"; mkfifo "$old"
          run y && fail 'special file accepted'
          [ -p "$old" ] || fail 'special file changed'
          ;;
        remove-failure)
          mkdir "$T/bin"
          cat > "$T/bin/rm" <<'STUB'
#!/bin/sh
for arg do
  if [ "$arg" = "$FAULT_SOURCE" ]; then : > "$FAULT_MARKER"; exit 1; fi
done
exec /bin/rm "$@"
STUB
          chmod +x "$T/bin/rm"
          result=0
          (cd "$T/work"; printf 'y\n' | PATH="$T/bin:/usr/bin:/bin" FAULT_SOURCE="$old" FAULT_MARKER="$T/fault" HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1 || result=$?
          [ -f "$T/fault" ] && [ "$result" -ne 0 ] && [ -f "$old" ] || fail 'deletion failure not reported or source lost'
          grep -qi 'cannot.*remov\|cannot.*delet\|failed.*delet' "$T/out" || fail 'deletion error not reported'
          ;;
        pending|pending-test-cases)
          specialist=style; [ "$MIGRATION_CASE" != pending-test-cases ] || specialist=test-cases
          put "$P/specialists/.migration-$specialist.pending" JOURNAL_SENTINEL
          run y && fail 'pending journal accepted'
          grep -qi unresolved "$T/out" || fail 'pending journal not reported unresolved'
          contains "$P/specialists/.migration-$specialist.pending" JOURNAL_SENTINEL || fail 'pending journal changed'
          ;;
        deletion)
          run y || fail 'confirmed deletion failed'
          for specialist in style test-cases; do
            for f in "$D/skills/review-code-$specialist/personal-preference.md" "$D/skills/review-code/$specialist/personal-preference.md"; do
              [ ! -e "$f" ] && [ ! -L "$f" ] || fail "old preference remains: $f"
            done
          done
          ! grep -Fq DELETE_PRIVATE_SENTINEL "$T/out" || fail 'private data leaked on deletion'
          run y || fail 'idempotent retry failed'
          ;;
      esac
      for pair in 'shared.md shared-before' 'specialists/style.md style-before' 'specialists/test-cases.md tests-before'; do
        set -- $pair; cmp -s "$P/$1" "$T/$2" || fail "new preference changed: $1"
      done
      for specialist in principles smells-refactoring design-patterns; do
        cmp -s "$P/specialists/$specialist.md" "$T/before-$specialist" || fail "new specialist preference changed: $specialist"
      done
      contains "$D/skills/review-code/custom.txt" CUSTOM_PRIVATE_SENTINEL || fail 'unrelated file changed'
      ! grep -E 'DELETE_PRIVATE_SENTINEL|SHARED_PRIVATE_SENTINEL|STYLE_PRIVATE_SENTINEL|TEST_PRIVATE_SENTINEL' "$T/out" || fail 'private data leaked to output'
      if [ "$MIGRATION_CASE" = deletion ] || [ "$MIGRATION_CASE" = absent ]; then
        [ -z "$(find "$D" -name '.migration*' -o -iname '*backup*')" ] || fail 'migration journal or backup created'
        ! grep -R -l DELETE_PRIVATE_SENTINEL "$D" > /dev/null || fail 'deleted preference copied elsewhere'
      fi
      if [ "$MIGRATION_CASE" = decline ] || [ "$MIGRATION_CASE" = pending ] || [ "$MIGRATION_CASE" = pending-test-cases ]; then
        for specialist in style test-cases; do
          contains "$D/skills/review-code-$specialist/personal-preference.md" DELETE_PRIVATE_SENTINEL && contains "$D/skills/review-code/$specialist/personal-preference.md" DELETE_PRIVATE_SENTINEL || fail 'preferences changed without authorization'
        done
      fi
      ;;
    partial-deletion-notice)
      put "$old" FIRST_PRIVATE_SENTINEL
      put "$current" SECOND_PRIVATE_SENTINEL
      put "$D/skills/review-code/SKILL.md" OLD_SKILL_SENTINEL
      mkdir "$T/bin"
      cat > "$T/bin/rm" <<'STUB'
#!/bin/sh
for arg do
  [ "$arg" != "$FAULT_SOURCE" ] || exit 1
done
exec /bin/rm "$@"
STUB
      chmod +x "$T/bin/rm"
      result=0
      (cd "$T/work"; printf 'y\n' | PATH="$T/bin:/usr/bin:/bin" FAULT_SOURCE="$current" HOME="$T/home" sh "$T/repo/install.sh") >"$T/out" 2>&1 || result=$?
      [ "$result" -ne 0 ] && [ ! -e "$old" ] && [ -f "$current" ] || fail 'partial deletion fault did not occur'
      grep -qi incomplete "$T/out" && grep -qi 'old personal guidance.*removed' "$T/out" || fail 'partial deletion incompleteness not reported'
      grep -qi 'updated.*skill.*new.*paths' "$T/out" || fail 'partial deletion update requirement missing'
      contains "$D/skills/review-code/SKILL.md" OLD_SKILL_SENTINEL || fail 'old skill overwritten'
      ;;
    skipped-after-deletion)
      put "$current" OLD_PRIVATE_SENTINEL
      put "$D/skills/review-code/SKILL.md" OLD_SKILL_SENTINEL
      put "$D/skills/review-code/custom.txt" CUSTOM_SENTINEL
      run y || fail 'installation with skipped review-code failed'
      [ ! -e "$current" ] || fail 'approved deletion did not occur'
      contains "$D/skills/review-code/SKILL.md" OLD_SKILL_SENTINEL || fail 'old skill overwritten'
      contains "$D/skills/review-code/custom.txt" CUSTOM_SENTINEL || fail 'customization overwritten'
      grep -qi incomplete "$T/out" || fail 'incomplete installation not reported'
      grep -qi 'old personal guidance.*removed' "$T/out" || fail 'removed guidance not reported'
      grep -qi 'updated.*skill.*new.*paths' "$T/out" || fail 'updated skill requirement not reported'
      grep -qi 'guided.*update' "$T/out" && grep -qi consent "$T/out" || fail 'guided update and separate consent not reported'
      ! grep -Fq OLD_PRIVATE_SENTINEL "$T/out" || fail 'preference content exposed'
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
  grep -qi 'custom files' "$T/out" || fail 'decline must explain deletion of custom files before confirmation'
  exit 0
fi
status=0
for case_name in agent-link-interrupt agent-copy-failure deletion decline absent no-new symlink hardlink parent-link special remove-failure pending pending-test-cases partial-deletion-notice skipped-after-deletion custom skill-copy-failure; do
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
mkdir -p "$D/agents" "$D/skills/space skill" "$D/skills/unrelated"
printf old > "$D/agents/orchestro.md"
printf custom > "$D/skills/space skill/custom"
printf custom > "$D/skills/space skill/personal-preference.md"
printf old-bundled > "$D/skills/space skill/SKILL.md"
printf keep > "$D/agents/unrelated.md"
printf keep > "$D/skills/unrelated/keep"
run y || fail 'confirmed installation failed'
[ "$(cat "$D/agents/orchestro.md")" = old ] || fail 'existing agent customization lost'
grep -Fq "Skipped existing agent file: $D/agents/orchestro.md" "$T/out" || fail 'skipped agent not reported'
for a in search plan review build; do cmp "$T/repo/agents/$a.md" "$D/agents/$a.md" || fail "agent $a differs"; done
[ "$(cat "$D/skills/space skill/personal-preference.md")" = custom ] || fail 'custom preference lost'
[ "$(cat "$D/skills/space skill/custom")" = custom ] || fail 'custom file lost'
if ! cmp -s "$T/repo/skills/space skill/SKILL.md" "$D/skills/space skill/SKILL.md"; then
  [ "$(cat "$D/skills/space skill/SKILL.md")" = old-bundled ] || fail 'skipped bundled skill changed'
  grep -qi skip "$T/out" && grep -Fq 'space skill' "$T/out" || fail 'skipped custom skill not reported'
fi
[ "$(cat "$D/agents/unrelated.md")" = keep ] && [ "$(cat "$D/skills/unrelated/keep")" = keep ] || fail 'unrelated files changed'
echo 'PASS: installation and custom file preservation'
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
) || status=1
exit "$status"
