# Style, naming, packages, and testing

**Adapted from Effective Go and the Uber Go Style Guide.** Reorganized by topic with combined guidance and historical notes; publisher navigation was removed or localized. Example code and authored labels are preserved.

[Skill entry](../SKILL.md) · [Offline provenance](../provenance/sources.md) · [Attribution](../licenses/NOTICE.md)

## Apply the guidance

- Format mechanically with `gofmt`; use tabs for indentation. Go has no fixed line limit; Uber suggests a soft target of 99 characters and wrapping when it improves readability. Separate standard-library imports from other imports. Apply consistent conventions at package scale or larger.
- Choose short, informative lowercase package names; callers already see the package qualifier, so don't repeat it in exported names. Avoid aliases unless required by a collision or a mismatch between the package name and the final import path component. Follow MixedCaps; test function names may contain underscores to group cases.
- Follow Uber's leading `_` rule for unexported package-level variables and constants, not for ordinary word separation. Named errors have their own `Err`/`err` convention. Avoid reusing predeclared names, including as method names, despite the usages in some Effective Go examples.
- Use repetitive table-driven cases with subtests when they make tests simpler, not when they introduce branching logic or obscure independent tests. When running parallel subtests, check the Go language version and loop declaration form. Lint consistently; use Uber's later linter section over its older `golint` references.
- Use the original sections below for doc comments, getters, interface and function naming, declaration grouping and order, semicolon insertion, string and `fmt` formatting, and blank imports for registration.

## Source sections

Use the headings for the adapted source explanations and original examples. Locations are for direct local file reads.

- [Uber: Introduction](#uber-introduction) — line 54
- [Uber: Avoid Using Built-In Names](#uber-avoid-using-built-in-names) — line 89
- [Uber: Avoid overly long lines](#uber-avoid-overly-long-lines) — line 179
- [Uber: Be Consistent](#uber-be-consistent) — line 192
- [Uber: Group Similar Declarations](#uber-group-similar-declarations) — line 215
- [Uber: Import Group Ordering](#uber-import-group-ordering) — line 378
- [Uber: Package Names](#uber-package-names) — line 414
- [Uber: Function Names](#uber-function-names) — line 430
- [Uber: Import Aliasing](#uber-import-aliasing) — line 440
- [Uber: Function Grouping and Ordering](#uber-function-grouping-and-ordering) — line 485
- [Uber: Prefix Unexported Globals with _](#uber-prefix-unexported-globals-with-_) — line 539
- [Uber: Use Raw String Literals to Avoid Escaping](#uber-use-raw-string-literals-to-avoid-escaping) — line 590
- [Uber: Format Strings outside Printf](#uber-format-strings-outside-printf) — line 614
- [Uber: Naming Printf-style Functions](#uber-naming-printf-style-functions) — line 639
- [Uber: Test Tables](#uber-test-tables) — line 661
- [Uber: Avoid Unnecessary Complexity in Table Tests](#uber-avoid-unnecessary-complexity-in-table-tests) — line 763
- [Uber: Parallel Tests](#uber-parallel-tests) — line 894
- [Uber: Linting](#uber-linting) — line 927
- [Uber: Lint Runners](#uber-lint-runners) — line 947
- [Effective Go: Publisher's scope note](#effective-go-publishers-scope-note) — line 956
- [Effective Go: Introduction](#effective-go-introduction) — line 965
- [Effective Go: Examples](#effective-go-examples) — line 984
- [Effective Go: Formatting](#effective-go-formatting) — line 994
- [Effective Go: Commentary](#effective-go-commentary) — line 1047
- [Effective Go: Names](#effective-go-names) — line 1058
- [Effective Go: Package names](#effective-go-package-names) — line 1068
- [Effective Go: Getters](#effective-go-getters) — line 1087
- [Effective Go: Interface names](#effective-go-interface-names) — line 1101
- [Effective Go: MixedCaps](#effective-go-mixedcaps) — line 1110
- [Effective Go: Semicolons](#effective-go-semicolons) — line 1117
- [Effective Go: Printing](#effective-go-printing) — line 1160
- [Effective Go: The blank identifier](#effective-go-the-blank-identifier) — line 1317
- [Effective Go: Unused imports and variables](#effective-go-unused-imports-and-variables) — line 1324
- [Effective Go: Import for side effect](#effective-go-import-for-side-effect) — line 1386

## Uber: Introduction

*Source: `src/intro.md` lines 1–37; rendered as `style.md` lines 75–108.*
No source-provided good/bad pair in this section.

**Scope:** These are Uber's production Go conventions, not just formatting. Its two-recent-minor-versions target is an upstream aim, not a guarantee that this pinned collection compiles or that isolated illustrative snippets are complete. Its older editor advice names `golint`; apply the later [Linting](#uber-linting) recommendation to use `revive`.

Styles are the conventions that govern our code. The term style is a bit of a
misnomer, since these conventions cover far more than just source file
formatting—gofmt handles that for us.

The goal of this guide is to manage this complexity by describing in detail the
Dos and Don'ts of writing Go code at Uber. These rules exist to keep the code
base manageable while still allowing engineers to use Go language features
productively.

This guide was originally created by Prashant Varanasi and Simon Newton as
a way to bring some colleagues up to speed with using Go. Over the years it has
been amended based on feedback from others.

These are Uber's idiomatic Go conventions. Many apply generally; some build on existing Go guides, in particular the Effective Go material included here.

The upstream guide identifies Effective Go, Go Common Mistakes, and Go Code Review Comments as influences.

We aim for the code samples to be accurate for the two most recent minor versions
of Go releases.

All code should be error-free when run through `golint` and `go vet`. We
recommend setting up your editor to:

- Run `goimports` on save
- Run `golint` and `go vet` to check for errors

Use editor integration to apply those checks consistently; no editor add-on is needed to read or apply this skill.

## Uber: Avoid Using Built-In Names

*Source: `src/builtin-name.md` lines 1–93; rendered as `style.md` lines 1510–1599.*

**Apply Uber in the overlap.** Effective Go's `Sequence.Copy` uses `copy` as a local name, and its recover example permits a local type's `error` method. Reusing the built-in name in a method selector does not lexically shadow the built-in; Uber still discourages the reuse. Preserve the original examples without following that choice.

The Go language specification outlines several built-in,
predeclared identifiers that should not be used as names within Go programs.

Depending on context, reusing these identifiers as names will either shadow
the original within the current lexical scope (and any nested scopes) or make
affected code confusing. In the best case, the compiler will complain; in the
worst case, such code may introduce latent, hard-to-grep bugs.

**Bad** / **Good**

**Bad**

```go
var error string
// `error` shadows the builtin

// or

func handleErrorMessage(error string) {
    // `error` shadows the builtin
}
```

**Good**

```go
var errorMessage string
// `error` refers to the builtin

// or

func handleErrorMessage(msg string) {
    // `error` refers to the builtin
}
```

**Bad**

```go
type Foo struct {
    // While these fields technically don't
    // constitute shadowing, grepping for
    // `error` or `string` strings is now
    // ambiguous.
    error  error
    string string
}

func (f Foo) Error() error {
    // `error` and `f.error` are
    // visually similar
    return f.error
}

func (f Foo) String() string {
    // `string` and `f.string` are
    // visually similar
    return f.string
}
```

**Good**

```go
type Foo struct {
    // `error` and `string` strings are
    // now unambiguous.
    err error
    str string
}

func (f Foo) Error() error {
    return f.err
}

func (f Foo) String() string {
    return f.str
}
```

Note that the compiler will not generate errors when using predeclared
identifiers, but tools such as `go vet` should correctly point out these and
other cases of shadowing.

## Uber: Avoid overly long lines

*Source: `src/line-length.md` lines 1–9; rendered as `style.md` lines 2355–2363.*
No source-provided good/bad pair in this section.

Avoid lines of code that require readers to scroll horizontally
or turn their heads too much.

We recommend a soft line length limit of **99 characters**.
Authors should aim to wrap lines before hitting this limit,
but it is not a hard limit.
Code is allowed to exceed this limit.

## Uber: Be Consistent

*Source: `src/consistency.md` lines 1–19; rendered as `style.md` lines 2365–2383.*
No source-provided good/bad pair in this section.

Some of the guidelines outlined in this document can be evaluated objectively;
others are situational, contextual, or subjective.

Above all else, **be consistent**.

Consistent code is easier to maintain, is easier to rationalize, requires less
cognitive overhead, and is easier to migrate or update as new conventions emerge
or classes of bugs are fixed.

Conversely, having multiple disparate or conflicting styles within a single
codebase causes maintenance overhead, uncertainty, and cognitive dissonance,
all of which can directly contribute to lower velocity, painful code reviews,
and bugs.

When applying these guidelines to a codebase, it is recommended that changes
are made at a package (or larger) level: application at a sub-package level
violates the above concern by introducing multiple styles into the same code.

## Uber: Group Similar Declarations

*Source: `src/decl-group.md` lines 1–175; rendered as `style.md` lines 2385–2559.*

**Scope:** Related declarations belong together. Uber's grouping of adjacent local variable declarations qualifies the ordinary `:=` preference; Effective Go's short-declaration rules explain the language behavior, not a contrary grouping rule.

Go supports grouping similar declarations.

**Bad** / **Good**

**Bad**

```go
import "a"
import "b"
```

**Good**

```go
import (
  "a"
  "b"
)
```

This also applies to constants, variables, and type declarations.

**Bad** / **Good**

**Bad**

```go

const a = 1
const b = 2



var a = 1
var b = 2



type Area float64
type Volume float64
```

**Good**

```go
const (
  a = 1
  b = 2
)

var (
  a = 1
  b = 2
)

type (
  Area float64
  Volume float64
)
```

Only group related declarations. Do not group declarations that are unrelated.

**Bad** / **Good**

**Bad**

```go
type Operation int

const (
  Add Operation = iota + 1
  Subtract
  Multiply
  EnvVar = "MY_ENV"
)
```

**Good**

```go
type Operation int

const (
  Add Operation = iota + 1
  Subtract
  Multiply
)

const EnvVar = "MY_ENV"
```

Groups are not limited in where they can be used. For example, you can use them
inside of functions.

**Bad** / **Good**

**Bad**

```go
func f() string {
  red := color.New(0xff0000)
  green := color.New(0x00ff00)
  blue := color.New(0x0000ff)

  // ...
}
```

**Good**

```go
func f() string {
  var (
    red   = color.New(0xff0000)
    green = color.New(0x00ff00)
    blue  = color.New(0x0000ff)
  )

  // ...
}
```

Exception: Variable declarations, particularly inside functions, should be
grouped together if declared adjacent to other variables. Do this for variables
declared together even if they are unrelated.

**Bad** / **Good**

**Bad**

```go
func (c *client) request() {
  caller := c.name
  format := "json"
  timeout := 5*time.Second
  var err error

  // ...
}
```

**Good**

```go
func (c *client) request() {
  var (
    caller  = c.name
    format  = "json"
    timeout = 5*time.Second
    err error
  )

  // ...
}
```

## Uber: Import Group Ordering

*Source: `src/import-group.md` lines 1–34; rendered as `style.md` lines 2564–2597.*

There should be two import groups:

- Standard library
- Everything else

This is the grouping applied by goimports by default.

**Bad** / **Good**

**Bad**

```go
import (
  "fmt"
  "os"
  "go.uber.org/atomic"
  "golang.org/x/sync/errgroup"
)
```

**Good**

```go
import (
  "fmt"
  "os"

  "go.uber.org/atomic"
  "golang.org/x/sync/errgroup"
)
```

## Uber: Package Names

*Source: `src/package-name.md` lines 1–15; rendered as `style.md` lines 2602–2613.*
No source-provided good/bad pair in this section.

When naming packages, choose a name that is:

- All lower-case. No capitals or underscores.
- Does not need to be renamed using named imports at most call sites.
- Short and succinct. Remember that the name is identified in full at every call
  site.
- Not plural. For example, `net/url`, not `net/urls`.
- Not "common", "util", "shared", or "lib". These are bad, uninformative names.

See the companion [Effective Go package naming guidance](#effective-go-package-names).

## Uber: Function Names

*Source: `src/function-name.md` lines 1–8; rendered as `style.md` lines 2615–2620.*
No source-provided good/bad pair in this section.

We follow the Go community's convention of using [MixedCaps for function
names]. An exception is made for test functions, which may contain underscores
for the purpose of grouping related test cases, e.g.,
`TestMyFunction_WhatIsBeingTested`.

## Uber: Import Aliasing

*Source: `src/import-alias.md` lines 1–43; rendered as `style.md` lines 2622–2664.*

Import aliasing must be used if the package name does not match the last
element of the import path.

```go
import (
  "net/http"

  client "example.com/client-go"
  trace "example.com/trace/v2"
)
```

In all other scenarios, import aliases should be avoided unless there is a
direct conflict between imports.

**Bad** / **Good**

**Bad**

```go
import (
  "fmt"
  "os"
  runtimetrace "runtime/trace"

  nettrace "golang.net/x/trace"
)
```

**Good**

```go
import (
  "fmt"
  "os"
  "runtime/trace"

  nettrace "golang.net/x/trace"
)
```

## Uber: Function Grouping and Ordering

*Source: `src/function-order.md` lines 1–52; rendered as `style.md` lines 2669–2720.*

- Functions should be sorted in rough call order.
- Functions in a file should be grouped by receiver.

Therefore, exported functions should appear first in a file, after
`struct`, `const`, `var` definitions.

A `newXYZ()`/`NewXYZ()` may appear after the type is defined, but before the
rest of the methods on the receiver.

Since functions are grouped by receiver, plain utility functions should appear
towards the end of the file.

**Bad** / **Good**

**Bad**

```go
func (s *something) Cost() {
  return calcCost(s.weights)
}

type something struct{ ... }

func calcCost(n []int) int {...}

func (s *something) Stop() {...}

func newSomething() *something {
    return &something{}
}
```

**Good**

```go
type something struct{ ... }

func newSomething() *something {
    return &something{}
}

func (s *something) Cost() {
  return calcCost(s.weights)
}

func (s *something) Stop() {...}

func calcCost(n []int) int {...}
```

## Uber: Prefix Unexported Globals with _

*Source: `src/global-name.md` lines 1–50; rendered as `style.md` lines 2845–2894.*

**Apply Uber in the overlap.** Effective Go illustrates unprefixed globals such as `timeZone`, `home`, `user`, and `gopath`, without teaching that an underscore prefix is forbidden. Use Uber's scope marker for unexported package-level variables and constants, with its explicit named-error exception.

Prefix unexported top-level `var`s and `const`s with `_` to make it clear when
they are used that they are global symbols.

Rationale: Top-level variables and constants have a package scope. Using a
generic name makes it easy to accidentally use the wrong value in a different
file.

**Bad** / **Good**

**Bad**

```go
// foo.go

const (
  defaultPort = 8080
  defaultUser = "user"
)

// bar.go

func Bar() {
  defaultPort := 9090
  ...
  fmt.Println("Default port", defaultPort)

  // We will not see a compile error if the first line of
  // Bar() is deleted.
}
```

**Good**

```go
// foo.go

const (
  _defaultPort = 8080
  _defaultUser = "user"
)
```

**Exception**: Unexported error values may use the prefix `err` without the underscore.
See [Error Naming](functions-errors.md#uber-error-naming).

## Uber: Use Raw String Literals to Avoid Escaping

*Source: `src/string-escape.md` lines 1–20; rendered as `style.md` lines 3360–3379.*

**Example fidelity:** The original pair changes both quoting and one word of the output; read it as an illustration of escaping, not as a behavior-preserving rewrite.

Go supports raw string literals,
which can span multiple lines and include quotes. Use these to avoid
hand-escaped strings which are much harder to read.

**Bad** / **Good**

**Bad**

```go
wantError := "unknown name:\"test\""
```

**Good**

```go
wantError := `unknown error:"test"`
```

## Uber: Format Strings outside Printf

*Source: `src/printf-const.md` lines 1–23; rendered as `style.md` lines 3612–3634.*

If you declare format strings for `Printf`-style functions outside a string
literal, make them `const` values.

This helps `go vet` perform static analysis of the format string.

**Bad** / **Good**

**Bad**

```go
msg := "unexpected values %v, %v\n"
fmt.Printf(msg, 1, 2)
```

**Good**

```go
const msg = "unexpected values %v, %v\n"
fmt.Printf(msg, 1, 2)
```

## Uber: Naming Printf-style Functions

*Source: `src/printf-name.md` lines 1–22; rendered as `style.md` lines 3639–3656.*
No source-provided good/bad pair in this section.

When you declare a `Printf`-style function, make sure that `go vet` can detect
it and check the format string.

This means that you should use predefined `Printf`-style function
names if possible. `go vet` will check these by default. See Printf family
for more information.

If using the predefined names is not an option, end the name you choose with
f: `Wrapf`, not `Wrap`. `go vet` can be asked to check specific `Printf`-style
names but they must end with f.

```shell
go vet -printfuncs=wrapf,statusf
```

This is a convention for the `go vet` Printf-family check.

## Uber: Test Tables

*Source: `src/test-table.md` lines 1–105; rendered as `style.md` lines 3660–3762.*

Table-driven tests with subtests can be a helpful pattern for writing tests
to avoid duplicating code when the core test logic is repetitive.

If a system under test needs to be tested against _multiple conditions_ where
certain parts of the inputs and outputs change, a table-driven test should
be used to reduce redundancy and improve readability.

**Bad** / **Good**

**Bad**

```go
// func TestSplitHostPort(t *testing.T)

host, port, err := net.SplitHostPort("192.0.2.0:8000")
require.NoError(t, err)
assert.Equal(t, "192.0.2.0", host)
assert.Equal(t, "8000", port)

host, port, err = net.SplitHostPort("192.0.2.0:http")
require.NoError(t, err)
assert.Equal(t, "192.0.2.0", host)
assert.Equal(t, "http", port)

host, port, err = net.SplitHostPort(":8000")
require.NoError(t, err)
assert.Equal(t, "", host)
assert.Equal(t, "8000", port)

host, port, err = net.SplitHostPort("1:8")
require.NoError(t, err)
assert.Equal(t, "1", host)
assert.Equal(t, "8", port)
```

**Good**

```go
// func TestSplitHostPort(t *testing.T)

tests := []struct{
  give     string
  wantHost string
  wantPort string
}{
  {
    give:     "192.0.2.0:8000",
    wantHost: "192.0.2.0",
    wantPort: "8000",
  },
  {
    give:     "192.0.2.0:http",
    wantHost: "192.0.2.0",
    wantPort: "http",
  },
  {
    give:     ":8000",
    wantHost: "",
    wantPort: "8000",
  },
  {
    give:     "1:8",
    wantHost: "1",
    wantPort: "8",
  },
}

for _, tt := range tests {
  t.Run(tt.give, func(t *testing.T) {
    host, port, err := net.SplitHostPort(tt.give)
    require.NoError(t, err)
    assert.Equal(t, tt.wantHost, host)
    assert.Equal(t, tt.wantPort, port)
  })
}
```

Test tables make it easier to add context to error messages, reduce duplicate
logic, and add new test cases.

We follow the convention that the slice of structs is referred to as `tests`
and each test case `tt`. Further, we encourage explicating the input and output
values for each test case with `give` and `want` prefixes.

```go
tests := []struct{
  give     string
  wantHost string
  wantPort string
}{
  // ...
}

for _, tt := range tests {
  // ...
}
```

## Uber: Avoid Unnecessary Complexity in Table Tests

*Source: `src/test-table.md` lines 107–237; rendered as `style.md` lines 3764–3894.*

Table tests can be difficult to read and maintain if the subtests contain conditional
assertions or other branching logic. Table tests should **NOT** be used whenever
there needs to be complex or conditional logic inside subtests (i.e. complex logic inside the `for` loop).

Large, complex table tests harm readability and maintainability because test readers may
have difficulty debugging test failures that occur.

Table tests like this should be split into either multiple test tables or multiple
individual `Test...` functions.

Some ideals to aim for are:

* Focus on the narrowest unit of behavior
* Minimize "test depth", and avoid conditional assertions (see below)
* Ensure that all table fields are used in all tests
* Ensure that all test logic runs for all table cases

In this context, "test depth" means "within a given test, the number of
successive assertions that require previous assertions to hold" (similar
to cyclomatic complexity).
Having "shallower" tests means that there are fewer relationships between
assertions and, more importantly, that those assertions are less likely
to be conditional by default.

Concretely, table tests can become confusing and difficult to read if they use multiple branching
pathways (e.g. `shouldError`, `expectCall`, etc.), use many `if` statements for
specific mock expectations (e.g. `shouldCallFoo`), or place functions inside the
table (e.g. `setupMocks func(*FooMock)`).

However, when testing behavior that only
changes based on changed input, it may be preferable to group similar cases
together in a table test to better illustrate how behavior changes across all inputs,
rather than splitting otherwise comparable units into separate tests
and making them harder to compare and contrast.

If the test body is short and straightforward,
it's acceptable to have a single branching pathway for success versus failure cases
with a table field like `shouldErr` to specify error expectations.

**Bad** / **Good**

**Bad**

```go
func TestComplicatedTable(t *testing.T) {
  tests := []struct {
    give          string
    want          string
    wantErr       error
    shouldCallX   bool
    shouldCallY   bool
    giveXResponse string
    giveXErr      error
    giveYResponse string
    giveYErr      error
  }{
    // ...
  }

  for _, tt := range tests {
    t.Run(tt.give, func(t *testing.T) {
      // setup mocks
      ctrl := gomock.NewController(t)
      xMock := xmock.NewMockX(ctrl)
      if tt.shouldCallX {
        xMock.EXPECT().Call().Return(
          tt.giveXResponse, tt.giveXErr,
        )
      }
      yMock := ymock.NewMockY(ctrl)
      if tt.shouldCallY {
        yMock.EXPECT().Call().Return(
          tt.giveYResponse, tt.giveYErr,
        )
      }

      got, err := DoComplexThing(tt.give, xMock, yMock)

      // verify results
      if tt.wantErr != nil {
        require.EqualError(t, err, tt.wantErr)
        return
      }
      require.NoError(t, err)
      assert.Equal(t, want, got)
    })
  }
}
```

**Good**

```go
func TestShouldCallX(t *testing.T) {
  // setup mocks
  ctrl := gomock.NewController(t)
  xMock := xmock.NewMockX(ctrl)
  xMock.EXPECT().Call().Return("XResponse", nil)

  yMock := ymock.NewMockY(ctrl)

  got, err := DoComplexThing("inputX", xMock, yMock)

  require.NoError(t, err)
  assert.Equal(t, "want", got)
}

func TestShouldCallYAndFail(t *testing.T) {
  // setup mocks
  ctrl := gomock.NewController(t)
  xMock := xmock.NewMockX(ctrl)

  yMock := ymock.NewMockY(ctrl)
  yMock.EXPECT().Call().Return("YResponse", nil)

  _, err := DoComplexThing("inputY", xMock, yMock)
  assert.EqualError(t, err, "Y failed")
}
```

This complexity makes it more difficult to change, understand, and prove the
correctness of the test.

While there are no strict guidelines, readability and maintainability should
always be top-of-mind when deciding between Table Tests versus separate tests
for multiple inputs/outputs to a system.

## Uber: Parallel Tests

*Source: `src/test-table.md` lines 239–265; rendered as `style.md` lines 3896–3922.*
No source-provided good/bad pair in this section.

**Version note:** Uber describes explicit rebinding to capture a test case, although its displayed code does not rebind. With pre–Go 1.22 semantics, a range variable reused across iterations is a capture hazard. Under Go 1.22 semantics, a new variable declared by the range clause has per-iteration scope; assignment to an already declared variable still reuses it. No code below has been repaired.

Parallel tests, like some specialized loops (for example, those that spawn
goroutines or capture references as part of the loop body),
must take care to explicitly assign loop variables within the loop's scope to
ensure that they hold the expected values.

```go
tests := []struct{
  give string
  // ...
}{
  // ...
}

for _, tt := range tests {
  t.Run(tt.give, func(t *testing.T) {
    t.Parallel()
    // ...
  })
}
```

In the example above, we must declare a `tt` variable scoped to the loop
iteration because of the use of `t.Parallel()` below.
If we do not do that, most or all tests will receive an unexpected value for
`tt`, or a value that changes as they're running.

## Uber: Linting

*Source: `src/lint.md` lines 1–22; rendered as `style.md` lines 4081–4096.*
No source-provided good/bad pair in this section.

More importantly than any "blessed" set of linters, lint consistently across a
codebase.

We recommend using the following linters at a minimum, because we feel that they
help to catch the most common issues and also establish a high bar for code
quality without being unnecessarily prescriptive:

- `errcheck` to ensure that errors are handled
- `goimports` to format code and manage imports
- `revive` to point out common style mistakes
- `govet` (the `go vet` analyzer) to analyze code for common mistakes
- `staticcheck` to do various static analysis checks

  > **Note**: `revive` is the modern, faster successor to the now-deprecated `golint`.

## Uber: Lint Runners

*Source: `src/lint.md` lines 24–38; rendered as `style.md` lines 4098–4107.*
No source-provided good/bad pair in this section.

Uber recommends `golangci-lint` as the default runner: it works well in larger codebases and can configure and run many linters together. Uber's guide repository has an example `.golangci.yml` for its recommended settings; that configuration is not required for this reference.

The runner supports multiple available linters. Use the recommendations above as a baseline and add linters that make sense for the project.

## Effective Go: Publisher's scope note

*Source: `_content/doc/effective_go.html` lines 7–14.*
No source-provided good/bad pair in this section.

**Publisher note:** Effective Go was written for the 2009 release and is not actively updated.
It remains a guide to the core language, but does not cover major later changes such as
generics, modules, or newer libraries.

## Effective Go: Introduction

*Source: `_content/doc/effective_go.html` lines 16–46.*
No source-provided good/bad pair in this section.

Go is an open-source programming language that focuses on simplicity, reliability, and
efficiency, specifically designed to make it easy to build software at scale. Although it
borrows ideas from existing languages, it has unusual properties that make effective Go programs
different in character from programs written in its relatives. A straightforward translation of
a C++ or Java program into Go is unlikely to produce a satisfactory result—Java programs are
written in Java, not Go. On the other hand, thinking about the problem from a Go perspective
could produce a successful but quite different program. In other words, to write Go well, it's
important to understand its properties and idioms. It's also important to know the established
conventions for programming in Go, such as naming, formatting, program construction, and so on,
so that programs you write will be easy for other Go programmers to understand.

Learn the language basics and program structure first. Effective Go gives tips for clear,
idiomatic code to complement the language specification and introductory material.

## Effective Go: Examples

*Source: `_content/doc/effective_go.html` lines 50–66.*
No source-provided good/bad pair in this section.

The Go package sources serve both as the core library and as examples of language use. Many
packages also include working, self-contained executable examples. Their documentation, code and
examples help explain implementation approaches; consult the locally available standard library
and its examples when studying these idioms.

## Effective Go: Formatting

*Source: `_content/doc/effective_go.html` lines 69–153.*
No source-provided good/bad pair in this section.

**Together:** The absence of a Go line limit does not conflict with Uber's soft 99-character target. Let the formatter own layout; wrap excessively long lines for readability.

Formatting issues are the most contentious but the least consequential. People can adapt to
different formatting styles but it's better if they don't have to, and less time is devoted to
the topic if everyone adheres to the same style. The problem is how to approach this Utopia
without a long prescriptive style guide.

With Go we take an unusual approach and let the machine take care of most formatting issues. The `gofmt` program (also available as `go fmt`, which operates at the package level rather than source file level) reads a Go program and emits the source in a standard style of indentation and vertical alignment, retaining and if necessary reformatting comments. If you want to know how to handle some new layout situation, run `gofmt`; if the answer doesn't seem right, rearrange your program (or file a bug about `gofmt`), don't work around it.

As an example, there's no need to spend time lining up the comments on the fields of a structure. `Gofmt` will do that for you. Given the declaration

```go
type T struct {
    name string // name of the object
    value int // its value
}
```

`gofmt` will line up the columns:

```go
type T struct {
    name    string // name of the object
    value   int    // its value
}
```

All Go code in the standard packages has been formatted with `gofmt`.

Some formatting details remain. Very briefly:

- Indentation

- We use tabs for indentation and `gofmt` emits them by default. Use spaces only if you must.

- Line length

- Go has no line length limit. Don't worry about overflowing a punched card. If a line feels too
long, wrap it and indent with an extra tab.

- Parentheses

- Go needs fewer parentheses than C and Java: control structures (`if`, `for`, `switch`) do not have parentheses in their syntax. Also, the operator precedence hierarchy is shorter and clearer, so x<<8 + y<<16 means what the spacing implies, unlike in the other languages.

```go
x<<8 + y<<16
```

## Effective Go: Commentary

*Source: `_content/doc/effective_go.html` lines 156–171.*
No source-provided good/bad pair in this section.

Go provides C-style `/* */` block comments and C++-style `//` line comments. Line comments are the norm; block comments appear mostly as package comments, but are useful within an expression or to disable large swaths of code.

Comments that appear before top-level declarations, with no intervening newlines, document the
declarations themselves. These doc comments are the primary documentation for a Go package or
command.

## Effective Go: Names

*Source: `_content/doc/effective_go.html` lines 173–182.*
No source-provided good/bad pair in this section.

Names are as important in Go as in any other language. They even have semantic effect: the
visibility of a name outside a package is determined by whether its first character is upper
case. It's therefore worth spending a little time talking about naming conventions in Go
programs.

## Effective Go: Package names

*Source: `_content/doc/effective_go.html` lines 185–248.*
No source-provided good/bad pair in this section.

When a package is imported, the package name becomes an accessor for the contents. After

```go
import "bytes"
```

the importing package can talk about `bytes.Buffer`. It's helpful if everyone using the package can use the same name to refer to its contents, which implies that the package name should be good: short, concise, evocative. By convention, packages are given lower case, single-word names; there should be no need for underscores or mixedCaps. Err on the side of brevity, since everyone using your package will be typing that name. And don't worry about collisions a priori. The package name is only the default name for imports; it need not be unique across all source code, and in the rare case of a collision the importing package can choose a different name to use locally. In any case, confusion is rare because the file name in the import determines just which package is being used.

Another convention is that the package name is the base name of its source directory; the package in `src/encoding/base64` is imported as `"encoding/base64"` but has name `base64`, not `encoding_base64` and not `encodingBase64`.

The importer of a package will use the name to refer to its contents, so exported names in the package can use that fact to avoid repetition. (Don't use the `import .` notation, which can simplify tests that must run outside the package they are testing, but should otherwise be avoided.) For instance, the buffered reader type in the `bufio` package is called `Reader`, not `BufReader`, because users see it as `bufio.Reader`, which is a clear, concise name. Moreover, because imported entities are always addressed with their package name, `bufio.Reader` does not conflict with `io.Reader`. Similarly, the function to make new instances of `ring.Ring`—which is the definition of a constructor in Go—would normally be called `NewRing`, but since `Ring` is the only type exported by the package, and since the package is called `ring`, it's called just `New`, which clients of the package see as `ring.New`. Use the package structure to help you choose good names.

Another short example is `once.Do`; `once.Do(setup)` reads well and would not be improved by writing `once.DoOrWaitUntilDone(setup)`. Long names don't automatically make things more readable. A helpful doc comment can often be more valuable than an extra long name.

## Effective Go: Getters

*Source: `_content/doc/effective_go.html` lines 250–269.*
No source-provided good/bad pair in this section.

Go doesn't provide automatic support for getters and setters. There's nothing wrong with providing getters and setters yourself, and it's often appropriate to do so, but it's neither idiomatic nor necessary to put `Get` into the getter's name. If you have a field called `owner` (lower case, unexported), the getter method should be called `Owner` (upper case, exported), not `GetOwner`. The use of upper-case names for export provides the hook to discriminate the field from the method. A setter function, if needed, will likely be called `SetOwner`. Both names read well in practice:

```go
owner := obj.Owner()
if owner != user {
    obj.SetOwner(user)
}
```

## Effective Go: Interface names

*Source: `_content/doc/effective_go.html` lines 271–293.*
No source-provided good/bad pair in this section.

By convention, one-method interfaces are named by the method name plus an -er suffix or similar modification to construct an agent noun: `Reader`, `Writer`, `Formatter`, `CloseNotifier` etc.

There are a number of such names and it's productive to honor them and the function names they capture. `Read`, `Write`, `Close`, `Flush`, `String` and so on have canonical signatures and meanings. To avoid confusion, don't give your method one of those names unless it has the same signature and meaning. Conversely, if your type implements a method with the same meaning as a method on a well-known type, give it the same name and signature; call your string-converter method `String` not `ToString`.

## Effective Go: MixedCaps

*Source: `_content/doc/effective_go.html` lines 295–301.*
No source-provided good/bad pair in this section.

Finally, the convention in Go is to use `MixedCaps` or `mixedCaps` rather than underscores to write multiword names.

## Effective Go: Semicolons

*Source: `_content/doc/effective_go.html` lines 303–364.*
No source-provided good/bad pair in this section.

Like C, Go's formal grammar uses semicolons to terminate statements, but unlike in C, those
semicolons do not appear in the source. Instead the lexer uses a simple rule to insert
semicolons automatically as it scans, so the input text is mostly free of them.

The rule is this. If the last token before a newline is an identifier (which includes words like `int` and `float64`), a basic literal such as a number or string constant, or one of the tokens

```go
break continue fallthrough return ++ -- ) }
```

the lexer always inserts a semicolon after the token. This could be summarized as, “if the
newline comes after a token that could end a statement, insert a semicolon”.

A semicolon can also be omitted immediately before a closing brace, so a statement such as

```go
    go func() { for { dst <- <-src } }()
```

needs no semicolons. Idiomatic Go programs have semicolons only in places such as `for` loop clauses, to separate the initializer, condition, and continuation elements. They are also necessary to separate multiple statements on a line, should you write code that way.

One consequence of the semicolon insertion rules is that you cannot put the opening brace of a control structure (`if`, `for`, `switch`, or `select`) on the next line. If you do, a semicolon will be inserted before the brace, which could cause unwanted effects. Write them like this

```go
if i < f() {
    g()
}
```

not like this

```go
if i < f()  // wrong!
{           // wrong!
    g()
}
```

## Effective Go: Printing

*Source: `_content/doc/effective_go.html` lines 1500–1720.*
No source-provided good/bad pair in this section.

**Scope:** Use `fmt` for the general formatting and aggregate-printing patterns below; use `strconv` for hot primitive conversions. The variadic `Min`/local `min` teaching examples predate the Go 1.21 built-in. Its fixed argument list is not a drop-in replacement for the variadic example.

Formatted printing in Go uses a style similar to C's `printf` family but is richer and more general. The functions live in the `fmt` package and have capitalized names: `fmt.Printf`, `fmt.Fprintf`, `fmt.Sprintf` and so on. The string functions (`Sprintf` etc.) return a string rather than filling in a provided buffer.

You don't need to provide a format string. For each of `Printf`, `Fprintf` and `Sprintf` there is another pair of functions, for instance `Print` and `Println`. These functions do not take a format string but instead generate a default format for each argument. The `Println` versions also insert a blank between arguments and append a newline to the output while the `Print` versions add blanks only if the operand on neither side is a string. In this example each line produces the same output.

```go
fmt.Printf("Hello %d\n", 23)
fmt.Fprint(os.Stdout, "Hello ", 23, "\n")
fmt.Println("Hello", 23)
fmt.Println(fmt.Sprint("Hello ", 23))
```

The formatted print functions `fmt.Fprint` and friends take as a first argument any object that implements the `io.Writer` interface; the variables `os.Stdout` and `os.Stderr` are familiar instances.

Here things start to diverge from C. First, the numeric formats such as `%d` do not take flags for signedness or size; instead, the printing routines use the type of the argument to decide these properties.

```go
var x uint64 = 1<<64 - 1
fmt.Printf("%d %x; %d %x\n", x, x, int64(x), int64(x))
```

prints

```go
18446744073709551615 ffffffffffffffff; -1 -1
```

If you just want the default conversion, such as decimal for integers, you can use the catchall format `%v` (for “value”); the result is exactly what `Print` and `Println` would produce. Moreover, that format can print any value, even arrays, slices, structs, and maps. Here is a print statement for the time zone map in [Effective Go: Maps](types-data.md#effective-go-maps).

```go
fmt.Printf("%v\n", timeZone)  // or just fmt.Println(timeZone)
```

which gives output:

```go
map[CST:-21600 EST:-18000 MST:-25200 PST:-28800 UTC:0]
```

For maps, `Printf` and friends sort the output lexicographically by key.

When printing a struct, the modified format `%+v` annotates the fields of the structure with their names, and for any value the alternate format `%#v` prints the value in full Go syntax.

```go
type T struct {
    a int
    b float64
    c string
}
t := &T{ 7, -2.35, "abc\tdef" }
fmt.Printf("%v\n", t)
fmt.Printf("%+v\n", t)
fmt.Printf("%#v\n", t)
fmt.Printf("%#v\n", timeZone)
```

prints

```go
&{7 -2.35 abc   def}
&{a:7 b:-2.35 c:abc     def}
&main.T{a:7, b:-2.35, c:"abc\tdef"}
map[string]int{"CST":-21600, "EST":-18000, "MST":-25200, "PST":-28800, "UTC":0}
```

(Note the ampersands.) That quoted string format is also available through `%q` when applied to a value of type `string` or `[]byte`. The alternate format `%#q` will use backquotes instead if possible. (The `%q` format also applies to integers and runes, producing a single-quoted rune constant.) Also, `%x` works on strings, byte arrays and byte slices as well as on integers, generating a long hexadecimal string, and with a space in the format (`% x`) it puts spaces between the bytes.

Another handy format is `%T`, which prints the type of a value.

```go
fmt.Printf("%T\n", timeZone)
```

prints

```go
map[string]int
```

If you want to control the default format for a custom type, all that's required is to define a method with the signature `String() string` on the type. For our simple type `T`, that might look like this.

```go
func (t *T) String() string {
    return fmt.Sprintf("%d/%g/%q", t.a, t.b, t.c)
}
fmt.Printf("%v\n", t)
```

to print in the format

```go
7/-2.35/"abc\tdef"
```

(If you need to print values of type `T` as well as pointers to `T`, the receiver for `String` must be of value type; this example used a pointer because that's more efficient and idiomatic for struct types. See the section below on pointers vs. value receivers for more information.)

Our `String` method is able to call `Sprintf` because the print routines are fully reentrant and can be wrapped this way. There is one important detail to understand about this approach, however: don't construct a `String` method by calling `Sprintf` in a way that will recur into your `String` method indefinitely. This can happen if the `Sprintf` call attempts to print the receiver directly as a string, which in turn will invoke the method again. It's a common and easy mistake to make, as this example shows.

```go
type MyString string

func (m MyString) String() string {
    return fmt.Sprintf("MyString=%s", m) // Error: will recur forever.
}
```

It's also easy to fix: convert the argument to the basic string type, which does not have the
method.

```go
type MyString string
func (m MyString) String() string {
    return fmt.Sprintf("MyString=%s", string(m)) // OK: note conversion.
}
```

In the initialization section we'll see another technique that avoids this recursion.

Another printing technique is to pass a print routine's arguments directly to another such routine. The signature of `Printf` uses the type `...interface{}` for its final argument to specify that an arbitrary number of parameters (of arbitrary type) can appear after the format.

```go
func Printf(format string, v ...interface{}) (n int, err error) {
```

Within the function `Printf`, `v` acts like a variable of type `[]interface{}` but if it is passed to another variadic function, it acts like a regular list of arguments. Here is the implementation of the function `log.Println` we used above. It passes its arguments directly to `fmt.Sprintln` for the actual formatting.

```go
// Println prints to the standard logger in the manner of fmt.Println.
func Println(v ...interface{}) {
    std.Output(2, fmt.Sprintln(v...))  // Output takes parameters (int, string)
}
```

We write `...` after `v` in the nested call to `Sprintln` to tell the compiler to treat `v` as a list of arguments; otherwise it would just pass `v` as a single slice argument.

There's even more to printing than we've covered here. See the `godoc` documentation for package `fmt` for the details.

By the way, a `...` parameter can be of a specific type, for instance `...int` for a min function that chooses the least of a list of integers:

```go
func Min(a ...int) int {
    min := int(^uint(0) >> 1)  // largest int
    for _, i := range a {
        if i < min {
            min = i
        }
    }
    return min
}
```

## Effective Go: The blank identifier

*Source: `_content/doc/effective_go.html` lines 2343–2356.*
No source-provided good/bad pair in this section.

We've mentioned the blank identifier a couple of times now, in the context of `for` `range` loops and maps. The blank identifier can be assigned or declared with any value of any type, with the value discarded harmlessly. It's a bit like writing to the Unix `/dev/null` file: it represents a write-only value to be used as a place-holder where a variable is needed but the actual value is irrelevant. It has uses beyond those we've seen already.

## Effective Go: Unused imports and variables

*Source: `_content/doc/effective_go.html` lines 2397–2432.*
No source-provided good/bad pair in this section.

It is an error to import a package or to declare a variable without using it. Unused imports
bloat the program and slow compilation, while a variable that is initialized but not used is at
least a wasted computation and perhaps indicative of a larger bug. When a program is under
active development, however, unused imports and variables often arise and it can be annoying to
delete them just to have the compilation proceed, only to have them be needed again later. The
blank identifier provides a workaround.

This half-written program has two unused imports (`fmt` and `io`) and an unused variable (`fd`), so it will not compile, but it would be nice to see if the code so far is correct.

```go
package main

import (
    "fmt"
    "io"
    "log"
    "os"
)

func main() {
    fd, err := os.Open("test.go")
    if err != nil {
        log.Fatal(err)
    }
    // TODO: use fd.
}
```

To silence complaints about the unused imports, use a blank identifier to refer to a symbol from the imported package. Similarly, assigning the unused variable `fd` to the blank identifier will silence the unused variable error. This version of the program does compile.

```go
package main

import (
    "fmt"
    "io"
    "log"
    "os"
)

var _ = fmt.Printf // For debugging; delete when done.
var _ io.Reader    // For debugging; delete when done.

func main() {
    fd, err := os.Open("test.go")
    if err != nil {
        log.Fatal(err)
    }
    // TODO: use fd.
    _ = fd
}
```

By convention, the global declarations to silence import errors should come right after the
imports and be commented, both to make them easy to find and as a reminder to clean things up
later.

## Effective Go: Import for side effect

*Source: `_content/doc/effective_go.html` lines 2434–2459.*
No source-provided good/bad pair in this section.

**Scope:** Registration by blank import is Uber's pluggable hook exception, not permission for routine environment access or spawning background goroutines during initialization.

An unused import like `fmt` or `io` in the previous example should eventually be used or removed: blank assignments identify code as a work in progress. But sometimes it is useful to import a package only for its side effects, without any explicit use. For example, during its `init` function, the `net/http/pprof` package registers HTTP handlers that provide debugging information. It has an exported API, but most clients need only the handler registration and access the data through a web page. To import the package only for its side effects, rename the package to the blank identifier:

```go
import _ "net/http/pprof"
```

This form of import makes clear that the package is being imported for its side effects, because
there is no other possible use of the package: in this file, it doesn't have a name. (If it did,
and we didn't use that name, the compiler would reject the program.)

## Source headings and adaptation scope

- **Guidelines**: heading in the rendered Uber guide; its content is indexed above.
- **Patterns**: heading in the rendered Uber guide; its content is indexed above.
- **Style**: heading in the rendered Uber guide; its content is indexed above.
- **Uber Go Style Guide**: heading in the rendered Uber guide; its content is indexed above.

See the [source and mapping indexes](../provenance/sources.md) and [attribution and licenses](../licenses/NOTICE.md).
