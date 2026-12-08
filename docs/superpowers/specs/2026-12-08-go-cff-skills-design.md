# Go CFF skills design

## Scope and evidence

Provide independent implementation and read-only review procedures, limited to
the supplied evidence. External facts below were supplied by Search, retrieved
2026-12-08; they have not been independently verified during execution.

- The supplied [Go proxy latest check](https://proxy.golang.org/go.uber.org/cff/@latest)
  identified `go.uber.org/cff` at `v0.0.0-20240514225903-4cdfe9553c2c`
  on that date. The supplied [go.mod](https://proxy.golang.org/go.uber.org/cff/@v/v0.0.0-20240514225903-4cdfe9553c2c.mod)
  states Go 1.19. Pin that version; do not claim it remains latest.
- The supplied [cff.go excerpt, lines 6–15](https://raw.githubusercontent.com/uber-go/cff/4cdfe9553c2c/cff.go)
  says directive files require the `cff` build constraint and `cff ./...`
  generation before build/test. The supplied [workflow documentation](https://raw.githubusercontent.com/uber-go/cff/4cdfe9553c2c/docs/workflow.md)
  distinguishes `go generate` when a `go:generate` directive was added from
  `cff ./...` otherwise. It does not establish a complete directive template.
- The supplied [CLI excerpt, lines 153–169](https://raw.githubusercontent.com/uber-go/cff/4cdfe9553c2c/cmd/cff/main.go)
  establishes defaults `foo.go` → `foo_gen.go` and `foo_test.go` →
  `foo_gen_test.go`. The supplied [CLI excerpt, lines 46–49 and 122–140](https://go-mod-viewer.appspot.com/go.uber.org/cff@v0.0.0-20240514225903-4cdfe9553c2c/cmd/cff/main.go)
  says `-file=PATH=OUTPUT` specifies a different output path; `-file=PATH`
  alone selects an input and does not necessarily override output. Stop and
  ask about unspecified cases.
- The supplied [Go source excerpt, lines 27–42](https://go.dev/src/cmd/go/internal/version/version.go)
  says `go version -m` prints embedded module version information when
  available. Missing or inconclusive metadata does not confirm the binary.
- The supplied Flow/Parallel facts describe Flow for type-linked tasks and
  Parallel for independent tasks. An account of a Flow/Tasks documentation
  disagreement and compiler rejection of `Tasks` lacks an execution test and
  does not support exact syntax or stronger behavior claims.

## Procedure and limits

Check the project module and identified generator binary against the pin.
Stop and ask on a mismatch or unconfirmed generator metadata, compound build
constraints, unspecified output handling, or absent reliable directive syntax.
Do not supply invented templates, API wiring, error handling, or compound
constraint determinations. The implementation procedure may build, vet and test
after the appropriate generation; review is read-only and asks for existing
outputs or evidence rather than generating or modifying artifacts. Timestamps
and headers do not establish generated-content consistency.

## Verification

Check each skill is at most 120 lines and has distinct frontmatter with a
quoted, purpose-bearing description. Compare procedures to the evidence above,
including the pin, version gate, workflow, mappings and stop conditions. Walk
through implementation and read-only review scenarios, including compound
constraints, unavailable metadata, mismatches and unspecified outputs. Check
that the skills are self-contained and have no cross-skill or package links.
Preserve existing Fx work and limit INSTALL.md changes to section 3.
