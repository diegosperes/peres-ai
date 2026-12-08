---
name: Implement Go CFF
description: "Use when implementing Go CFF work to verify the generator and follow the evidenced generation workflow."
---

# Implement Go CFF

1. Check the project module with `go list -m go.uber.org/cff`. The required
   version is `v0.0.0-20240514225903-4cdfe9553c2c`. Identify the generator
   binary and inspect it with `go version -m` against that version. Embedded
   module information may not be available. Stop and ask if either version
   mismatches, the binary cannot be identified, or its metadata is missing
   or inconclusive; the project module version alone does not verify it.
2. Use Flow for type-linked tasks and Parallel for independent tasks. Obtain
   reliable directive syntax before writing directives; if it is unavailable,
   stop and ask. Directive files require the `cff` build constraint. For
   compound constraints, stop and ask rather than determining their behavior.
3. Before generating, identify output handling. The established defaults are
   `foo.go` → `foo_gen.go` and `foo_test.go` → `foo_gen_test.go`.
   `-file=PATH=OUTPUT` specifies a different output path; `-file=PATH` alone
   selects an input and does not necessarily override output. Stop and ask
   about unspecified output handling, including other `-file` cases.
4. Generate before build and test: use `go generate` when a `go:generate`
   directive was added; otherwise use `cff ./...`. Then run `go build ./...`,
   `go vet ./...`, and `go test ./...` as appropriate. Report failures and
   checks not run.
