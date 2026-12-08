---
name: Review Go CFF
description: "Use when reviewing Go CFF work to check the evidenced workflow without modifying project artifacts."
---

# Review Go CFF

Review read-only. If a required command or evidence is unavailable, ask for its
output or supporting evidence. Run a command only if it can be performed
read-only; otherwise request existing output. Do not generate or modify project
artifacts.

1. Inspect the project module with `go list -m go.uber.org/cff`. The required
   version is `v0.0.0-20240514225903-4cdfe9553c2c`. Identify the generator
   binary and inspect it with `go version -m` against that version. Embedded
   module information may not be available. Stop and ask if either version
   mismatches, the binary cannot be identified, or its metadata is missing
   or inconclusive; the project module version alone does not verify it.
2. Inspect directive files for the required `cff` build constraint. Stop and
   ask about compound constraints. Flow is for type-linked tasks; Parallel
   is for independent tasks. If reliable directive syntax is unavailable,
   stop and ask rather than approving unsupported syntax.
3. Inspect the recorded generation workflow: generation precedes build and
   test; `go generate` is the choice when a `go:generate` directive was
   added, and `cff ./...` otherwise. Do not run either in review.
4. Inspect output handling. Established defaults are `foo.go` → `foo_gen.go`
   and `foo_test.go` → `foo_gen_test.go`. `-file=PATH=OUTPUT` specifies a
   different output path; `-file=PATH` alone selects an input and does not
   necessarily override output. Stop and ask about unspecified cases,
   including other `-file` cases. Do not infer generated-content consistency
   from timestamps or headers; ask for supporting evidence.
5. Request existing build, vet and test outputs if needed; do not run checks
   that generate or modify artifacts. Report findings and unavailable evidence.
