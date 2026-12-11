#!/bin/sh
# Copy the bundled agents and skills after a single informed confirmation.
set -u

review_notice() {
  printf '%s\n' 'INCOMPLETE: An updated review-code skill was not established.'
  if [ "${preference_deleted:-0}" = 1 ]; then
    printf '%s\n' 'Old personal guidance was removed; an updated review-code skill is needed to use the new shared and specialist paths.'
  fi
  printf '%s\n' 'Use the guided update in INSTALL.md with separate consent for eligible maintained files; preserve customizations and never automatically overwrite them.'
}
stop() {
  printf 'Installation stopped: %s\n' "$*" >&2
  if [ "${preference_deleted:-0}" = 1 ] && [ "${review_updated:-0}" = 0 ]; then review_notice >&2; fi
  exit 1
}
[ -n "${HOME-}" ] || stop 'HOME is not set.'
case $HOME in /*) ;; *) stop 'HOME must be absolute.' ;; esac
home=$(CDPATH= cd "$HOME" 2>/dev/null && pwd -P) || stop 'HOME is not an accessible directory.'
[ "$home" = "$HOME" ] || stop 'HOME must not contain symlinks or noncanonical components.'
repo=$(CDPATH= cd "$(dirname "$0")" 2>/dev/null && pwd -P) || stop 'Cannot resolve repository.'
[ ! -L "$0" ] || stop 'Installer must not be a symlink.'
dest=${home%/}/.config/opencode
agents='orchestro search plan review build'

# Check each existing destination component without following a symlink.
for p in "$home/.config" "$dest" "$dest/agents" "$dest/skills"; do
  [ ! -L "$p" ] || stop "Unsafe symlink: $p"
  if [ -e "$p" ] && [ ! -d "$p" ]; then stop "Not a directory: $p"; fi
  if [ -d "$p" ] && { [ ! -r "$p" ] || [ ! -x "$p" ]; }; then stop "Inaccessible directory: $p"; fi
done
# Resolve a possibly nonexistent destination via its existing parent. HOME and
# each component above have already been checked, so this is lexical/physical.
if [ "$repo" = / ]; then stop 'Repository and destination overlap.'; fi
case "$dest/" in "$repo/"*) stop 'Repository and destination overlap.' ;; esac
case "$repo/" in "$dest/"*) stop 'Repository and destination overlap.' ;; esac
[ -d "$repo/agents" ] && [ ! -L "$repo/agents" ] || stop 'Unsafe agents source.'
[ -d "$repo/skills" ] && [ ! -L "$repo/skills" ] || stop 'Unsafe skills source.'

# find performs metadata checks only: do not read installed preferences.
check_tree() {
  target=$1
  [ ! -L "$target" ] || return 1
  [ -e "$target" ] || return 0
  bad=$(find "$target" \( -type l -o \( -type f -links +1 \) -o \( ! -type f ! -type d \) \) -print 2>/dev/null) || return 1
  [ -z "$bad" ]
}
# Diagnose, but never automatically remove, a possible interrupted agent
# publication. Matching inode metadata is only a lead for manual inspection.
agent_recovery_hint() {
  [ -f "$target" ] && [ ! -L "$target" ] || return
  target_id=$(stat -f '%d:%i' "$target" 2>/dev/null) ||
    target_id=$(stat -c '%d:%i' "$target" 2>/dev/null) || return
  for candidate in "$dest"/agents/.install.*/agent; do
    [ ! -L "${candidate%/agent}" ] && [ -f "$candidate" ] && [ ! -L "$candidate" ] || continue
    candidate_id=$(stat -f '%d:%i' "$candidate" 2>/dev/null) ||
      candidate_id=$(stat -c '%d:%i' "$candidate" 2>/dev/null) || continue
    [ "$candidate_id" = "$target_id" ] || continue
    printf 'Possible interrupted agent staging link: %s\n' "$candidate" >&2
    printf '%s\n' 'Preserve the destination and all other files. Inspect the staging path and confirm it is only a redundant link to the destination; if certain and authorized, unlink only that staging file, then remove its directory only if empty. Otherwise preserve it and seek help. Retry after safe reconciliation.' >&2
  done
}
for a in $agents; do
  src=$repo/agents/$a.md
  [ -f "$src" ] && [ ! -L "$src" ] || stop "Missing or unsafe source: $src"
  target=$dest/agents/$a.md
  check_tree "$target" || { agent_recovery_hint; stop "Unsafe destination: $target"; }
  if [ -e "$target" ] && [ ! -f "$target" ]; then stop "Not a regular file: $target"; fi
done
for src in "$repo"/skills/*; do
  [ -e "$src" ] || [ -L "$src" ] || continue
  [ ! -L "$src" ] || stop "Unsafe skill source symlink: $src"
  [ -d "$src" ] || continue
  [ -f "$src/SKILL.md" ] || continue
  check_tree "$src" || stop "Unsafe skill source: $src"
  target=$dest/skills/${src##*/}
  check_tree "$target" || stop "Unsafe skill destination: $target"
  if [ -e "$target" ] && [ ! -d "$target" ]; then stop "Not a directory: $target"; fi
done
for p in "$dest/review-code" "$dest/review-code/specialists" \
  "$dest/skills/review-code-style" "$dest/skills/review-code-test-cases" \
  "$dest/skills/review-code" "$dest/skills/review-code/style" "$dest/skills/review-code/test-cases"; do
  [ ! -L "$p" ] || stop "Unsafe directory: $p"
  if [ -e "$p" ] && [ ! -d "$p" ]; then stop "Not a directory: $p"; fi
  if [ -d "$p" ] && { [ ! -r "$p" ] || [ ! -x "$p" ]; }; then stop "Inaccessible directory: $p"; fi
done
for specialist in style test-cases; do
  for p in "$dest/skills/review-code-$specialist/personal-preference.md" \
    "$dest/skills/review-code/$specialist/personal-preference.md"; do
    check_tree "$p" || stop "Unsafe preference: $p"
    if [ -e "$p" ]; then
      [ -f "$p" ] || stop "Non-regular preference: $p"
    fi
  done
done
printf 'The following agent files will be installed if absent; existing agent files will be skipped:\n'
for a in $agents; do printf '  %s\n' "$dest/agents/$a.md"; done
printf 'The following skill directories will be installed or skipped if already present:\n'
for src in "$repo"/skills/*; do
  [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
  printf '  %s\n' "$dest/skills/${src##*/}"
done
printf '%s\n' 'WARNING: Existing skill directories are skipped to preserve custom files and personal preferences.'
printf '%s\n' 'After confirmation, these old personal preference files will be permanently deleted with no backup:'
for specialist in style test-cases; do
  printf '  %s\n' "$dest/skills/review-code-$specialist/personal-preference.md"
  printf '  %s\n' "$dest/skills/review-code/$specialist/personal-preference.md"
done
printf '%s\n' 'Old installed skills may lose their preferences. Contents are not read, copied, or migrated.'
printf 'Proceed? [y/N] '
IFS= read -r answer || answer=
case $answer in y|Y|yes|YES) ;; *) echo 'Cancelled; no changes made.'; exit 0 ;; esac

preference_deleted=0
review_updated=0
review_skipped=0
# Report every planned item according to the index at which execution stopped.
report() {
  failed_index=$1
  i=0
  printf '\nInstallation result:\n'
  for a in $agents; do
    i=$((i + 1)); item=$dest/agents/$a.md
    if [ "$i" -lt "$failed_index" ]; then state='completed-or-skipped'; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
    printf '%s: %s\n' "$state" "$item"
  done
  for src in "$repo"/skills/*; do
    [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
    i=$((i + 1)); item=$dest/skills/${src##*/}
    if [ "$i" -lt "$failed_index" ]; then state='completed-or-skipped'; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
    printf '%s: %s\n' "$state" "$item"
  done
  if [ "$review_skipped" = 1 ] || { [ "$preference_deleted" = 1 ] && [ "$review_updated" = 0 ]; }; then
    review_notice
  fi
}
# Preserve unresolved journals from the earlier unshipped migration implementation.
for specialist in style test-cases; do
  journal=$dest/review-code/specialists/.migration-$specialist.pending
  if [ -e "$journal" ] || [ -L "$journal" ]; then
    stop "Migration recovery unresolved: preserve journal $journal and all preferences; seek authorized manual reconciliation before retrying."
  fi
done
# Recheck path components and metadata immediately before each unlink. No source
# content is read or copied. A concurrent path replacement remains a race.
for specialist in style test-cases; do
  for p in "$dest/skills/review-code-$specialist/personal-preference.md" \
    "$dest/skills/review-code/$specialist/personal-preference.md"; do
    for dir in "$home/.config" "$dest" "$dest/skills" "${p%/*}"; do
      [ ! -L "$dir" ] || stop "Unsafe directory: $dir"
      if [ -e "$dir" ] && [ ! -d "$dir" ]; then stop "Not a directory: $dir"; fi
    done
    # The nested path has an additional component.
    [ ! -L "$dest/skills/review-code" ] || stop "Unsafe directory: $dest/skills/review-code"
    check_tree "$p" || stop "Unsafe preference: $p"
    if [ -e "$p" ]; then
      [ -f "$p" ] || stop "Non-regular preference: $p"
      rm "$p" || stop "Cannot delete preference: $p"
      preference_deleted=1
    fi
  done
done
i=0
for a in $agents; do
  i=$((i + 1))
  target=$dest/agents/$a.md
  if [ -e "$target" ] || [ -L "$target" ]; then
    printf 'Skipped existing agent file: %s\n' "$target"
    continue
  fi
  if ! mkdir -p "$dest/agents"; then report "$i"; exit 1; fi
  agent_stage=$(mktemp -d "$dest/agents/.install.XXXXXXXX") || { report "$i"; exit 1; }
  if ! cp "$repo/agents/$a.md" "$agent_stage/agent"; then
    rm -rf "$agent_stage"; report "$i"; exit 1
  fi
  # link(1) performs an atomic no-clobber link(2), including when the target
  # appears concurrently as a file, symlink, or directory.
  if ! link "$agent_stage/agent" "$target"; then
    rm -rf "$agent_stage"; report "$i"; exit 1
  fi
  if ! rm -rf "$agent_stage"; then report "$i"; exit 1; fi
done
for src in "$repo"/skills/*; do
  [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
  i=$((i + 1)); target=$dest/skills/${src##*/}
  if [ -d "$target" ]; then
    printf 'Skipped existing skill directory: %s\n' "$target"
    [ "${src##*/}" != review-code ] || review_skipped=1
    continue
  fi
  if ! mkdir -p "$dest/skills"; then report "$i"; exit 1; fi
  skill_stage=$(mktemp -d "$dest/skills/.install.XXXXXXXX") || { report "$i"; exit 1; }
  if ! cp -R "$src" "$skill_stage/skill"; then rm -rf "$skill_stage"; report "$i"; exit 1; fi
  if [ "${src##*/}" = review-code ]; then
    rm -f "$skill_stage/skill/style/personal-preference.md" "$skill_stage/skill/test-cases/personal-preference.md" || { rm -rf "$skill_stage"; report "$i"; exit 1; }
  fi
  if ! mv "$skill_stage/skill" "$target"; then rm -rf "$skill_stage"; report "$i"; exit 1; fi
  [ "${src##*/}" != review-code ] || review_updated=1
  rmdir "$skill_stage" || { report "$i"; exit 1; }
done
report "$((i + 1))"
