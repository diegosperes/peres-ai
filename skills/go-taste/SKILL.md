---
name: go-taste
description: "Use for the shared Go lint verification after Go source changes."
---

sh <installed-skill>/run.sh <module>

`<module>` is the path to the Go module root directory containing `go.mod`.

## Changed Go formatting protocol

For direct and Forge work, capture a trustworthy task-start baseline before any
task edits, including staged, unstaged and untracked content and old/new rename
paths, and continuously record actual task writes. Before formatting and
affected-module lint, reconcile the baseline and write record against current
staged, unstaged and untracked changes. Git status alone cannot attribute task
ownership, pre-existing changes or others' writes. A missing or inadequate
baseline or write record cannot be recreated after edits: block before formatting
if baseline, ownership, attribution or reconciliation is insufficient. No Go
changes makes formatting and lint separately not applicable; deletion-only is
still a Go change.

Select only existing, individually whole-file-owned, task-changed `.go` regular
files. Include generated files only when explicitly owned and changed; report
limitations and never regenerate. For renames, format only the eligible existing
new path, report the deleted old path, and preserve old/new module discovery for
lint. Report deletions without formatting and lint affected old modules when
discoverable and authorized; identify nested modules independently.

Validate each absolute path, containment, ownership, regular-file identity and
symlink-free components; reject symlinks, hard links, ambiguous aliases and
unsafe concurrent changes. Revalidate identity and authorization immediately
before each write; block and report inability to prove safety. Preserve spaces,
newlines and leading dashes as individually quoted arguments, never parse
newline-delimited filenames or use unquoted expansions, and never target a
directory, glob or recursive path.

Verify task-compatible local Go and gofmt versions, availability, command
interface, permissions and all authorized side effects. First run `gofmt -s`
separately for every selected absolute file, safely capturing each candidate in
owned temporary storage. This non-writing precheck is not a formatting-clean
test. Compare each candidate with the original baseline and recorded task edits,
including prior staged, unstaged and untracked user content. Record affirmative
evidence that all pre-existing user changes are preserved. Whole-file ownership,
diff hunks and alignment boundaries alone do not generally prove preservation.
Otherwise block before any formatter write unless the requester separately and
explicitly authorizes the identified alterations to pre-existing content; never
infer authorization from ownership. A fixture authorization is not real
authorization. If any precheck fails or any candidate lacks evidence or
authorization, stop before all formatter writes.

Only after every precheck succeeds, run `gofmt -s -w` separately on each
validated absolute individual file. Immediately before each write revalidate
identity, authorization, input and candidate; block on change or uncertainty.
Never use `--fix`. On write failure or target change, stop: earlier writes and
even the failing target may be partial. Never automatically roll back. Report
exact attempted, completed and unattempted paths, commands, version, exit
statuses, diagnostics, preservation evidence or explicit authorization, and
possible partial writes for inspection. Prechecks do not make writes atomic.
After successful formatting, run the existing separately authorized module lint
gate unchanged, retaining diagnostic, suppression, plugin, per-target reporting,
non-execution and coverage requirements. If blocked, report it and do not claim
completion.

Require a verified `go-taste` v2.1.6 binary on `PATH` built with
the matching `commentlint` module plugin. Check the candidate's version,
plugin loading, and a real diagnostic before relying on it. A stock
`golangci-lint` is not a fallback; report missing, incompatible, or
unverified binaries and load failures as blocked rather than success.

The `.custom-gcl.yml` build configuration uses `./commentlint` relative to
the build configuration's working directory. Build from an isolated copy of
the skill tree, with an explicitly owned output directory. The builder clones
and downloads dependencies; those operations and placing the binary on `PATH`
require separate authorization. Do not install it automatically.

Normal golangci-lint suppression, exclusions, and source selection still
apply: a `//nolint` directive can suppress a finding. Existing installed
skills may be stale because installation can skip them; inspect the installed
copy and report the limitation. Do not overwrite an existing skill without
separate authorization.
