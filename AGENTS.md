# Repository instructions

## OpenCode bundle

- Edit agent definitions in `agents/*.md` and skills in `skills/<name>/SKILL.md`; keep support files beside their entrypoints. There is no package build or bundled runtime plugin.
- Use [INSTALL.md](INSTALL.md) for guided setup, but check current agent front matter, skill entrypoints, and the installer before trusting its inventory or dispatch examples.
- [`install.sh`](install.sh) targets `$HOME/.config/opencode`. After confirmation it overwrites matching Markdown agent files and the SDET and SWE review contracts, and replaces whole matching skill directories, including local customizations. It does not apply [`opencode.template.json`](opencode.template.json) or remove destination-only agent files. Use the test harness, not your real home, to verify changes.
- [review-code](skills/review-code/SKILL.md) requires three independent `sdet-quality-assurance` workers.

## Verification

- From the repo root, run `sh tests/install-test.sh`. This uses temporary homes and mostly synthetic fixtures; `direct-modes` uses BSD/macOS `stat -f`. A pass verifies installer behavior, not live OpenCode discovery or dispatch.
- Run one case with `MIGRATION_CASE=direct-replacement sh tests/install-test.sh`; case names are at the end of [the test script](tests/install-test.sh).
