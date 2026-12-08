# Go Fx Skills: Design

Date: 2026-12-08

## Intent

Weak-capability models cannot implement or review `go.uber.org/fx` wiring because
the dependency graph is implicit. Correctness lives in relationships that no
single function signature shows.

## Goal

Two self-contained skills, `implement-go-fx` and `review-go-fx`, that are
procedural rather than advisory: ordered steps, commands, explicit stop
conditions.

## Non-goals

No Cadence, Zap, `uber-go/config`, logging prescriptions, `dig` review, code
generation, or installer changes beyond adding the two skills to the copy list.

## Approaches considered

- One skill with two modes.
- Two self-contained skills.
- One implement skill with a review tail.

Chosen: two self-contained skills, because the installer copies only `SKILL.md`
and a single-purpose document suits a weak model.

## Central device

The graph statement: written before code in implement mode, reconstructed from
code in review mode.

## Constraints

- ≤120 lines per skill.
- Imperative numbered steps.
- At most one level of branching.
- Every rule paired with a detection command.
- Explicit stop conditions.

## Version policy

`go.uber.org/fx` v1.24.0, Go 1.22 at that tag; follow `go.mod` when it differs.

## Evidence policy

`go list -m go.uber.org/fx`, `go build ./...`, `go vet ./...`, `go test ./...`.
If commands cannot run, ask the user; never invent results.

## Deliverables

`skills/implement-go-fx/SKILL.md`, `skills/review-go-fx/SKILL.md`, and the
`INSTALL.md` section 3 update.
