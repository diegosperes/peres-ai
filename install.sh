#!/bin/sh
# Install bundled agents and replace bundled skill directories.
set -eu

printf '%s\n' 'WARNING: Matching agent and contract files will be overwritten.'
printf '%s\n' 'Matching skill directories will be entirely replaced; extra files and personal preferences inside them will be lost.'
printf 'Proceed? [y/N] '
IFS= read -r answer || answer=
case $answer in
  [yY]|[yY][eE][sS]) ;;
  *) printf '%s\n' 'Cancelled; no changes made.'; exit 0 ;;
esac

repo=$(CDPATH= cd "$(dirname "$0")" && pwd -P)
dest=$HOME/.config/opencode
mkdir -p "$dest/agents" "$dest/skills"

for src in "$repo"/agents/*.md \
  "$repo/agents/search.contract.yaml" "$repo/agents/review.contract.yaml" \
  "$repo/agents/build.contract.yaml" "$repo/agents/plan.contract.yaml"; do
  cp "$src" "$dest/agents/${src##*/}"
done

for src in "$repo"/skills/*; do
  [ -d "$src" ] && [ -f "$src/SKILL.md" ] || continue
  target=$dest/skills/${src##*/}
  rm -rf "$target"
  cp -R "$src" "$target"
done
printf 'Installed bundled agents, contracts, and skills in %s\n' "$dest"
