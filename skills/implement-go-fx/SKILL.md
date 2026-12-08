---
name: Implement Go Fx
description: "Use when writing or changing dependency wiring in a Go application that uses go.uber.org/fx, or when asked to add fx to a Go service."
---
# Implement Go Fx

Scope: `go.uber.org/fx` only. Target v1.24.0 with Go 1.22; if `go.mod` says otherwise, follow `go.mod` and state the version.

## 1. Decide whether Fx belongs
Ask in order. Stop at the first match.

1. Is the package a library imported by others? → Stop. Return plain constructors. Libraries must not import `fx`.
2. Does the repo already build an app with `fx`? Find `fx.New`. → Use that composition root, its module names, its file layout. Never create a second `fx.New`.
3. Does the change wire fewer than three dependencies? → Stop. Pass arguments to constructors.
4. Otherwise continue.

## 2. Write the graph statement
Before any code, output these lines. One per provided type, invoked entry point, lifecycle owner.

```text
PROVIDE *store.Store      <- store.New
PROVIDE store.Store       <- fx.Annotate(store.NewPostgres, fx.As(new(store.Store)))
INVOKE  *http.Server      <- app.registerRoutes
HOOK    *store.Store      OnStart=connect OnStop=close
```

Rules: a type appears once; every line must be satisfiable by step 3; two lines providing one type means stop and ask which wins.

## 3. Write the code
Module — one per feature:

```go
var Module = fx.Module("store",
	fx.Provide(NewStore, NewService),
	fx.Invoke(RegisterRoutes),
)
```

Provider — concrete result, error second, no I/O:

```go
func NewService(st *Store, cfg Config) (*Service, error) {
	if st == nil {
		return nil, errors.New("store: nil dependency")
	}
	return &Service{store: st, cfg: cfg}, nil
}
```

Interface binding:

```go
fx.Provide(fx.Annotate(NewPostgres, fx.As(new(Store))))
```

Lifecycle — every goroutine, listener or worker:

```go
func NewServer(lc fx.Lifecycle, h *Handler) *http.Server {
	srv := &http.Server{Addr: ":8080", Handler: h}
	lc.Append(fx.Hook{
		OnStart: func(context.Context) error {
			go func() { _ = srv.ListenAndServe() }()
			return nil
		},
		OnStop: func(ctx context.Context) error { return srv.Shutdown(ctx) },
	})
	return srv
}
```

Rules:
- `OnStop` must use its `ctx`. Never `context.Background()`.
- `go`, `net.Listen`, `http.ListenAndServe` belong only inside `OnStart`.
- `fx.Invoke` may only register routes or start work through a hook. Otherwise move the constructor to `fx.Provide`.

Config — values, never globals:

```go
fx.Supply(Config{Addr: ":8080"})
```

Test — one per module:

```go
func TestModuleWires(t *testing.T) {
	if err := fx.ValidateApp(Module, fx.Replace(Config{})); err != nil {
		t.Fatal(err)
	}
}

func TestModuleRuns(t *testing.T) {
	app := fxtest.New(t, Module, fx.Replace(Config{}))
	app.RequireStart().RequireStop()
}
```

## 4. Prove it
Run these and paste the real output:

```sh
go list -m go.uber.org/fx
go build ./...
go vet ./...
go test ./...
```

If you cannot run commands, ask the user to run these four and paste the output. Never write a result you did not see.

## 5. Stop and ask
- `go.mod` has no `go.uber.org/fx` and the task did not ask to add it.
- Two constructors provide the same type.
- A required config value has no source.
- `ValidateApp` reports a cycle or a missing type.

## 6. Self-check
Answer explicitly:
1. Each graph statement line and the code line that satisfies it.
2. The four commands and their results, or the user's pasted output.
3. Any stop condition that fired.
