# Repository instructions

## OpenCode bundle

- Edit agent definitions in `agents/*.md` and skills in `skills/<name>/SKILL.md`; keep skill support files beside their entrypoints. There is no package build or bundled runtime plugin.
- Use [INSTALL.md](INSTALL.md) for guided setup, but check current agent front matter, skill entrypoints, and the installer before trusting its inventory or dispatch examples. The four `agents/*.contract.yaml` files are legacy payloads, not worker definitions.
- [`install.sh`](install.sh) targets `$HOME/.config/opencode`. After confirmation it overwrites matching agent/contract files and replaces whole matching skill directories, including local customizations. It does not apply [`opencode.template.json`](opencode.template.json) or remove stale agents. Use the test harness, not your real home, to verify changes.
- [Forge](skills/forge/SKILL.md) runs only on explicit invocation and interprets [`ForgeReviewPolicy.tla`](skills/forge/ForgeReviewPolicy.tla); the model does not dispatch workers. Forge uses `software-architect` and `software-engineer`; [review-code](skills/review-code/SKILL.md) instead requires three independent `sdet-quality-assurance` workers.

## Verification

- From the repo root, run `sh tests/install-test.sh`. This uses temporary homes and mostly synthetic fixtures; `direct-modes` uses BSD/macOS `stat -f`. A pass verifies installer behavior, not live OpenCode discovery or dispatch.
- Run one case with `MIGRATION_CASE=direct-replacement sh tests/install-test.sh`; case names are at the end of [the test script](tests/install-test.sh). Even single-case runs assert review contract lines and compare build and plan contracts byte-for-byte.
