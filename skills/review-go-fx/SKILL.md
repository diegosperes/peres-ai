---
name: Review Go Fx
description: "Use when reviewing or auditing dependency wiring in Go code that uses go.uber.org/fx, or when asked whether an fx module is correct."
---

# Review Go Fx

Read-only. Never edit. Scope: `go.uber.org/fx` only. If `dig` is used directly, report `out of scope: dig` once and continue with the fx code.

## 1. Rebuild the graph statement

Read every file importing `go.uber.org/fx` and the constructors they name. Output:

```text
PROVIDE <type> <- <constructor>  (<file>:<line>)
INVOKE  <entry> <- <function>    (<file>:<line>)
HOOK    <owner> OnStart=<fn> OnStop=<fn>  (<file>:<line>)
```

A type used but never provided is **C0** (blocker).

## 2. Run the ten checks

| ID | A hit is a finding when | Command |
|---|---|---|
| C1 | `fx` is imported outside the composition root (`cmd/`, `internal/app/`, or the `main` package calling `fx.New`) | `grep -rn '"go.uber.org/fx"' --include='*.go' .` |
| C2 | fewer than 3 `fx.Provide` calls in total — Fx not warranted | `grep -rc 'fx.Provide(' --include='*.go' .` |
| C3 | an `fx.In` struct has exactly one field | `grep -rn -A6 'fx.In' --include='*.go' .` |
| C4 | an `fx.Invoke` function neither registers a route/handler nor starts work in a hook | `grep -rn -A5 'fx.Invoke(' --include='*.go' .` |
| C5 | `go func`, `net.Listen`, or `http.ListenAndServe` sits in a constructor, not `OnStart` | `grep -rn -E 'go func|net\.Listen|http\.ListenAndServe' --include='*.go' .` |
| C6 | `OnStop` ignores its `ctx` or passes `context.Background()` | `grep -rn -A8 'OnStop' --include='*.go' .` |
| C7 | a package-level mutable `var` is also provided | `grep -rn -E '^var [A-Z]' --include='*.go' .` |
| C8 | one type is provided twice without `fx.As`, `fx.Replace`, or `fx.Decorate` | graph statement from step 1 |
| C9 | no `fx.ValidateApp` in any `_test.go` | `grep -rn 'ValidateApp' --include='*_test.go' .` |
| C10 | `fx.Extract` is used, or the module is older than v1.24.0 | `grep -rn 'fx.Extract' --include='*.go' .` and `go list -m go.uber.org/fx` |

## 3. Prove the build

```sh
go build ./...
go vet ./...
go test ./...
```

If you cannot run them, ask the user to run and paste. Never assume a result.

## 4. Report

One block per finding:

```text
[BLOCKER] internal/app/app.go:42 — C4 construction hidden in Invoke
Graph: *mailer.Client has no consumer; fx.Invoke(mailer.NewClient) only constructs it.
Fix: remove the Invoke; add fx.Provide(mailer.NewClient); take *mailer.Client where used.
```

Severity: C0, C1, C4, C8 blocker; C2, C5, C6, C7, C9 major; C3, C10 minor.

Close with the counts:

```text
BLOCKER <n>  MAJOR <n>  MINOR <n>
```

## 5. Stop and ask

- No `go.mod`, or `fx` is not a dependency.
- The graph cannot be rebuilt: dynamic `As` targets, or more than one `fx.New` root.
- Commands are unavailable and the user has not pasted output.
