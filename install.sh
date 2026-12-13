#!/bin/sh
# Copy the bundled agents and skills after a single informed confirmation.
set -u

review_notice() {
  printf '%s\n' 'INCOMPLETE: An updated review-code skill was not established.'
  printf '%s\n' 'Use the guided update in INSTALL.md with separate consent for eligible maintained files; preserve customizations and never automatically overwrite them.'
}
go_taste_notice() {
  printf '%s\n' 'INCOMPLETE: go-taste activation may be incomplete because the above artifact was skipped.'
  printf '%s\n' 'Use the guided update in INSTALL.md with separate consent for eligible maintained files; preserve customizations and never automatically overwrite them.'
}
stop() {
  printf 'Installation stopped: %s\n' "$*" >&2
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
contract_src=$repo/agents/search.contract.yaml
[ -f "$contract_src" ] && [ ! -L "$contract_src" ] || stop "Missing or unsafe source: $contract_src"
contract_target=$dest/agents/search.contract.yaml
check_tree "$contract_target" || { agent_recovery_hint; stop "Unsafe destination: $contract_target"; }
if [ -e "$contract_target" ] && [ ! -f "$contract_target" ]; then stop "Not a regular file: $contract_target"; fi
review_contract_src=$repo/agents/review.contract.yaml
[ -f "$review_contract_src" ] && [ ! -L "$review_contract_src" ] || stop "Missing or unsafe source: $review_contract_src"
review_contract_target=$dest/agents/review.contract.yaml
check_tree "$review_contract_target" || { agent_recovery_hint; stop "Unsafe destination: $review_contract_target"; }
if [ -e "$review_contract_target" ] && [ ! -f "$review_contract_target" ]; then stop "Not a regular file: $review_contract_target"; fi
build_contract_src=$repo/agents/build.contract.yaml
[ -f "$build_contract_src" ] && [ ! -L "$build_contract_src" ] || stop "Missing or unsafe source: $build_contract_src"
build_contract_target=$dest/agents/build.contract.yaml
check_tree "$build_contract_target" || { agent_recovery_hint; stop "Unsafe destination: $build_contract_target"; }
if [ -e "$build_contract_target" ] && [ ! -f "$build_contract_target" ]; then stop "Not a regular file: $build_contract_target"; fi
plan_contract_src=$repo/agents/plan.contract.yaml
[ -f "$plan_contract_src" ] && [ ! -L "$plan_contract_src" ] || stop "Missing or unsafe source: $plan_contract_src"
plan_contract_target=$dest/agents/plan.contract.yaml
check_tree "$plan_contract_target" || { agent_recovery_hint; stop "Unsafe destination: $plan_contract_target"; }
if [ -e "$plan_contract_target" ] && [ ! -f "$plan_contract_target" ]; then stop "Not a regular file: $plan_contract_target"; fi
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
for p in "$dest/review-code" "$dest/review-code/specialists"; do
  [ ! -L "$p" ] || stop "Unsafe directory: $p"
  if [ -e "$p" ] && [ ! -d "$p" ]; then stop "Not a directory: $p"; fi
  if [ -d "$p" ] && { [ ! -r "$p" ] || [ ! -x "$p" ]; }; then stop "Inaccessible directory: $p"; fi
done
printf 'The following agent files will be installed if absent; existing agent files will be skipped:\n'
for a in $agents; do printf '  %s\n' "$dest/agents/$a.md"; done
printf 'The Search behavioral contract will be installed if absent; an existing contract will be skipped:\n'
printf '  %s\n' "$contract_target"
printf 'The Review behavioral contract will be installed if absent; an existing contract will be skipped:\n'
printf '  %s\n' "$review_contract_target"
printf 'The Build behavioral contract will be installed if absent; an existing contract will be skipped:\n'
printf '  %s\n' "$build_contract_target"
printf 'The Plan behavioral contract will be installed if absent; an existing contract will be skipped:\n'
printf '  %s\n' "$plan_contract_target"
printf 'The following skill directories will be installed or skipped if already present:\n'
for src in "$repo"/skills/*; do
  [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
  printf '  %s\n' "$dest/skills/${src##*/}"
done
printf '%s\n' 'WARNING: Existing skill directories are skipped to preserve custom files and personal preferences.'
printf 'Proceed? [y/N] '
IFS= read -r answer || answer=
case $answer in y|Y|yes|YES) ;; *) echo 'Cancelled; no changes made.'; exit 0 ;; esac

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
  i=$((i + 1)); item=$contract_target
  if [ "$i" -lt "$failed_index" ]; then state='completed-or-skipped'; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
  printf '%s: %s\n' "$state" "$item"
  i=$((i + 1)); item=$review_contract_target
  if [ "$i" -lt "$failed_index" ]; then state='completed-or-skipped'; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
  printf '%s: %s\n' "$state" "$item"
  i=$((i + 1)); item=$build_contract_target
  if [ "$i" -lt "$failed_index" ]; then state='completed-or-skipped'; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
  printf '%s: %s\n' "$state" "$item"
  i=$((i + 1)); item=$plan_contract_target
  if [ "$i" -lt "$failed_index" ]; then state='completed-or-skipped'; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
  printf '%s: %s\n' "$state" "$item"
  for src in "$repo"/skills/*; do
    [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
    i=$((i + 1)); item=$dest/skills/${src##*/}
    if [ "$i" -lt "$failed_index" ]; then state='completed-or-skipped'; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
    printf '%s: %s\n' "$state" "$item"
  done
  if [ "$review_skipped" = 1 ]; then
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
i=0
for a in $agents; do
  i=$((i + 1))
  target=$dest/agents/$a.md
  if [ -e "$target" ] || [ -L "$target" ]; then
    printf 'Skipped existing agent file: %s\n' "$target"
    [ "$a" != build ] || go_taste_notice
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
i=$((i + 1))
if [ -e "$contract_target" ] || [ -L "$contract_target" ]; then
  printf 'Skipped existing Search contract: %s\n' "$contract_target"
else
  if ! mkdir -p "$dest/agents"; then report "$i"; exit 1; fi
  contract_stage=$(mktemp -d "$dest/agents/.install.XXXXXXXX") || { report "$i"; exit 1; }
  if ! cp "$contract_src" "$contract_stage/contract"; then
    rm -rf "$contract_stage"; report "$i"; exit 1
  fi
  if ! link "$contract_stage/contract" "$contract_target"; then
    rm -rf "$contract_stage"; report "$i"; exit 1
  fi
  if ! rm -rf "$contract_stage"; then report "$i"; exit 1; fi
fi
i=$((i + 1))
if [ -e "$review_contract_target" ] || [ -L "$review_contract_target" ]; then
  printf 'Skipped existing Review contract: %s\n' "$review_contract_target"
else
  if ! mkdir -p "$dest/agents"; then report "$i"; exit 1; fi
  review_contract_stage=$(mktemp -d "$dest/agents/.install.XXXXXXXX") || { report "$i"; exit 1; }
  if ! cp "$review_contract_src" "$review_contract_stage/contract"; then
    rm -rf "$review_contract_stage"; report "$i"; exit 1
  fi
  if ! link "$review_contract_stage/contract" "$review_contract_target"; then
    rm -rf "$review_contract_stage"; report "$i"; exit 1
  fi
  if ! rm -rf "$review_contract_stage"; then report "$i"; exit 1; fi
fi
i=$((i + 1))
if [ -e "$build_contract_target" ] || [ -L "$build_contract_target" ]; then
  printf 'Skipped existing Build contract: %s\n' "$build_contract_target"
  go_taste_notice
else
  if ! mkdir -p "$dest/agents"; then report "$i"; exit 1; fi
  build_contract_stage=$(mktemp -d "$dest/agents/.install.XXXXXXXX") || { report "$i"; exit 1; }
  if ! cp "$build_contract_src" "$build_contract_stage/contract"; then
    rm -rf "$build_contract_stage"; report "$i"; exit 1
  fi
  if ! link "$build_contract_stage/contract" "$build_contract_target"; then
    rm -rf "$build_contract_stage"; report "$i"; exit 1
  fi
  if ! rm -rf "$build_contract_stage"; then report "$i"; exit 1; fi
fi
i=$((i + 1))
if [ -e "$plan_contract_target" ] || [ -L "$plan_contract_target" ]; then
  printf 'Skipped existing Plan contract: %s\n' "$plan_contract_target"
else
  if ! mkdir -p "$dest/agents"; then report "$i"; exit 1; fi
  plan_contract_stage=$(mktemp -d "$dest/agents/.install.XXXXXXXX") || { report "$i"; exit 1; }
  if ! cp "$plan_contract_src" "$plan_contract_stage/contract"; then
    rm -rf "$plan_contract_stage"; report "$i"; exit 1
  fi
  if ! link "$plan_contract_stage/contract" "$plan_contract_target"; then
    rm -rf "$plan_contract_stage"; report "$i"; exit 1
  fi
  if ! rm -rf "$plan_contract_stage"; then report "$i"; exit 1; fi
fi
for src in "$repo"/skills/*; do
  [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
  i=$((i + 1)); target=$dest/skills/${src##*/}
  if [ -d "$target" ]; then
    printf 'Skipped existing skill directory: %s\n' "$target"
    [ "${src##*/}" != review-code ] || review_skipped=1
    [ "${src##*/}" != go-taste ] || go_taste_notice
    continue
  fi
  if ! mkdir -p "$dest/skills"; then report "$i"; exit 1; fi
  skill_stage=$(mktemp -d "$dest/skills/.install.XXXXXXXX") || { report "$i"; exit 1; }
  if ! cp -R "$src" "$skill_stage/skill"; then rm -rf "$skill_stage"; report "$i"; exit 1; fi
  if ! mv "$skill_stage/skill" "$target"; then rm -rf "$skill_stage"; report "$i"; exit 1; fi
  rmdir "$skill_stage" || { report "$i"; exit 1; }
done
report "$((i + 1))"
