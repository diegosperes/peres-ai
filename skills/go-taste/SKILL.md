---
name: go-taste
description: "Use for the shared Go lint verification after Go source changes."
---

sh <installed-skill>/run.sh <module>

`<module>` is the path to the Go module root directory containing `go.mod`.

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
