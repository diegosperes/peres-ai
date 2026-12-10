#!/bin/sh
# Copy the bundled agents and skills after a single informed confirmation.
set -u

stop() { printf 'Installation stopped: %s\n' "$*" >&2; exit 1; }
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
for a in $agents; do
  src=$repo/agents/$a.md
  [ -f "$src" ] && [ ! -L "$src" ] || stop "Missing or unsafe source: $src"
  target=$dest/agents/$a.md
  check_tree "$target" || stop "Unsafe destination: $target"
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
printf 'The following agent files will be replaced:\n'
for a in $agents; do printf '  %s\n' "$dest/agents/$a.md"; done
printf 'The following skill directories will be replaced:\n'
for src in "$repo"/skills/*; do
  [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
  printf '  %s\n' "$dest/skills/${src##*/}"
done
printf '%s\n' 'WARNING: Replacing each matched skill directory deletes all custom files and personal preferences in it; repository preference files will be copied. No backup or rollback is performed.'
printf 'Proceed? [y/N] '
IFS= read -r answer || answer=
case $answer in y|Y|yes|YES) ;; *) echo 'Cancelled; no changes made.'; exit 0 ;; esac

# Report every planned item according to the index at which execution stopped.
report() {
  failed_index=$1
  i=0
  printf '\nInstallation result:\n'
  for a in $agents; do
    i=$((i + 1)); item=$dest/agents/$a.md
    if [ "$i" -lt "$failed_index" ]; then state=completed; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
    printf '%s: %s\n' "$state" "$item"
  done
  for src in "$repo"/skills/*; do
    [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
    i=$((i + 1)); item=$dest/skills/${src##*/}
    if [ "$i" -lt "$failed_index" ]; then state=completed; elif [ "$i" -eq "$failed_index" ]; then state=failed; else state=unattempted; fi
    printf '%s: %s\n' "$state" "$item"
  done
}
i=0
for a in $agents; do
  i=$((i + 1))
  if ! mkdir -p "$dest/agents" || ! cp "$repo/agents/$a.md" "$dest/agents/$a.md"; then report "$i"; exit 1; fi
done
for src in "$repo"/skills/*; do
  [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
  i=$((i + 1)); target=$dest/skills/${src##*/}
  if ! mkdir -p "$dest/skills" || ! rm -rf "$target" || ! cp -R "$src" "$target"; then report "$i"; exit 1; fi
done
report "$((i + 1))"
