# Declarations, types, and data

**Adapted from Effective Go and the Uber Go Style Guide.** Reorganized by topic with combined guidance and historical notes; publisher navigation was removed or localized. Example code and authored labels are preserved.

[Skill entry](../SKILL.md) · [Offline provenance](../provenance/sources.md) · [Attribution](../licenses/NOTICE.md)

## Apply the guidance

- Copy slices and maps when you retain inputs or expose mutable internal state. Passing a caller-owned output buffer for deliberate mutation is a separate contract. Preserve the difference between a nil slice and a non-nil empty slice where serialization matters.
- Use named fields and selective forwarding when embedding would expose implementation through an exported struct, including embedding an interface into a struct. Composing small interfaces into a larger interface is different and remains valid. Distinguish pointer-receiver call shorthand from interface method-set satisfaction and verify important conformance at compile time.
- Prefer keyed struct literals except optional field names in test tables for structs of three or fewer fields. Omit zero fields unless their names communicate meaning. Use `var` for a zero struct value and `&T{}` for a struct pointer; Effective Go also documents what `new` does. Prefer `make` for empty maps and literals for a fixed set of entries.
- Prefer explicit setup to `init` for environment-dependent work. If `init` is warranted, keep it deterministic and side-effect-light; some complex setup, registration hooks, and deterministic precomputation are exceptions to avoiding `init`. Don't spawn goroutines there or exit there. Default enum values start at one unless zero is a useful default.
- Use the `time` package's types and methods. Distinguish instants from durations, a calendar day from 24 elapsed hours, and explicit units or RFC 3339 text at external boundaries when native types cannot be used.
- Follow Uber's comma-ok assertion rule even where early Effective Go examples assume the dynamic type; preserve the language mechanics described below.

## Source sections

Use the headings for the adapted source explanations and original examples. Locations are for direct local file reads.

- [Uber: Pointers to Interfaces](#uber-pointers-to-interfaces) — line 72
- [Uber: Verify Interface Compliance](#uber-verify-interface-compliance) — line 90
- [Uber: Receivers and Interfaces](#uber-receivers-and-interfaces) — line 163
- [Uber: Zero-value Mutexes are Valid](#uber-zero-value-mutexes-are-valid) — line 241
- [Uber: Copy Slices and Maps at Boundaries](#uber-copy-slices-and-maps-at-boundaries) — line 321
- [Uber: Receiving Slices and Maps](#uber-receiving-slices-and-maps) — line 331
- [Uber: Returning Slices and Maps](#uber-returning-slices-and-maps) — line 369
- [Uber: Start Enums at One](#uber-start-enums-at-one) — line 422
- [Uber: Use `"time"` to handle time](#uber-use-time-to-handle-time) — line 479
- [Uber: Use `time.Time` for instants of time](#uber-use-timetime-for-instants-of-time) — line 499
- [Uber: Use `time.Duration` for periods of time](#uber-use-timeduration-for-periods-of-time) — line 524
- [Uber: Use `time.Time` and `time.Duration` with external systems](#uber-use-timetime-and-timeduration-with-external-systems) — line 569
- [Uber: Handle Type Assertion Failures](#uber-handle-type-assertion-failures) — line 624
- [Uber: Avoid Mutable Globals](#uber-avoid-mutable-globals) — line 650
- [Uber: Avoid Embedding Types in Public Structs](#uber-avoid-embedding-types-in-public-structs) — line 724
- [Uber: Avoid `init()`](#uber-avoid-init) — line 851
- [Uber: Use field tags in marshaled structs](#uber-use-field-tags-in-marshaled-structs) — line 965
- [Uber: Top-level Variable Declarations](#uber-top-level-variable-declarations) — line 1011
- [Uber: Embedding in Structs](#uber-embedding-in-structs) — line 1052
- [Uber: Local Variable Declarations](#uber-local-variable-declarations) — line 1201
- [Uber: nil is a valid slice](#uber-nil-is-a-valid-slice) — line 1253
- [Uber: Use Field Names to Initialize Structs](#uber-use-field-names-to-initialize-structs) — line 1339
- [Uber: Omit Zero Value Fields in Structs](#uber-omit-zero-value-fields-in-structs) — line 1377
- [Uber: Use `var` for Zero Value Structs](#uber-use-var-for-zero-value-structs) — line 1424
- [Uber: Initializing Struct References](#uber-initializing-struct-references) — line 1449
- [Uber: Initializing Maps](#uber-initializing-maps) — line 1476
- [Uber: Functional Options](#uber-functional-options) — line 1546
- [Effective Go: Redeclaration and reassignment](#effective-go-redeclaration-and-reassignment) — line 1692
- [Effective Go: Data](#effective-go-data) — line 1725
- [Effective Go: Allocation with `new`](#effective-go-allocation-with-new) — line 1730
- [Effective Go: Constructors and composite literals](#effective-go-constructors-and-composite-literals) — line 1759
- [Effective Go: Allocation with `make`](#effective-go-allocation-with-make) — line 1820
- [Effective Go: Arrays](#effective-go-arrays) — line 1851
- [Effective Go: Slices](#effective-go-slices) — line 1886
- [Effective Go: Two-dimensional slices](#effective-go-two-dimensional-slices) — line 1945
- [Effective Go: Maps](#effective-go-maps) — line 1998
- [Effective Go: Append](#effective-go-append) — line 2079
- [Effective Go: Initialization](#effective-go-initialization) — line 2115
- [Effective Go: Constants](#effective-go-constants) — line 2125
- [Effective Go: Variables](#effective-go-variables) — line 2180
- [Effective Go: The init function](#effective-go-the-init-function) — line 2198
- [Effective Go: Methods](#effective-go-methods) — line 2225
- [Effective Go: Pointers vs. Values](#effective-go-pointers-vs-values) — line 2230
- [Effective Go: Interfaces and other types](#effective-go-interfaces-and-other-types) — line 2283
- [Effective Go: Interfaces](#effective-go-interfaces) — line 2288
- [Effective Go: Conversions](#effective-go-conversions) — line 2332
- [Effective Go: Interface conversions and type assertions](#effective-go-interface-conversions-and-type-assertions) — line 2364
- [Effective Go: Generality](#effective-go-generality) — line 2427
- [Effective Go: Interfaces and methods](#effective-go-interfaces-and-methods) — line 2468
- [Effective Go: Interface checks](#effective-go-interface-checks) — line 2582
- [Effective Go: Embedding](#effective-go-embedding) — line 2620

## Uber: Pointers to Interfaces

*Source: `src/interface-pointer.md` lines 1–14; rendered as `style.md` lines 112–125.*
No source-provided good/bad pair in this section.

You almost never need a pointer to an interface. You should be passing
interfaces as values—the underlying data can still be a pointer.

An interface is two fields:

1. A pointer to some type-specific information. You can think of this as
  "type."
2. Data pointer. If the data stored is a pointer, it’s stored directly. If
  the data stored is a value, then a pointer to the value is stored.

If you want interface methods to modify the underlying data, you must use a
pointer.

## Uber: Verify Interface Compliance

*Source: `src/interface-compliance.md` lines 1–72; rendered as `style.md` lines 127–198.*

**When to check:** Effective Go omits a separate assertion when an existing static conversion already checks conformance. Apply Uber's check when interface satisfaction is an API contract, when a family must implement the same interface, or when breakage would affect users. This is not a requirement to assert every incidental implementation.

Verify interface compliance at compile time where appropriate. This includes:

- Exported types that are required to implement specific interfaces as part of
  their API contract
- Exported or unexported types that are part of a collection of types
  implementing the same interface
- Other cases where violating an interface would break users

**Bad** / **Good**

**Bad**

```go
type Handler struct {
  // ...
}



func (h *Handler) ServeHTTP(
  w http.ResponseWriter,
  r *http.Request,
) {
  ...
}
```

**Good**

```go
type Handler struct {
  // ...
}

var _ http.Handler = (*Handler)(nil)

func (h *Handler) ServeHTTP(
  w http.ResponseWriter,
  r *http.Request,
) {
  // ...
}
```

The statement `var _ http.Handler = (*Handler)(nil)` will fail to compile if
`*Handler` ever stops matching the `http.Handler` interface.

The right hand side of the assignment should be the zero value of the asserted
type. This is `nil` for pointer types (like `*Handler`), slices, and maps, and
an empty struct for struct types.

```go
type LogHandler struct {
  h   http.Handler
  log *zap.Logger
}

var _ http.Handler = LogHandler{}

func (h LogHandler) ServeHTTP(
  w http.ResponseWriter,
  r *http.Request,
) {
  // ...
}
```

## Uber: Receivers and Interfaces

*Source: `src/interface-receiver.md` lines 1–78; rendered as `style.md` lines 200–273.*
No source-provided good/bad pair in this section.

Methods with value receivers can be called on pointers as well as values.
Methods with pointer receivers can only be called on pointers or addressable values.

For example,

```go
type S struct {
  data string
}

func (s S) Read() string {
  return s.data
}

func (s *S) Write(str string) {
  s.data = str
}

// We cannot get pointers to values stored in maps, because they are not
// addressable values.
sVals := map[int]S{1: {"A"}}

// We can call Read on values stored in the map because Read
// has a value receiver, which does not require the value to
// be addressable.
sVals[1].Read()

// We cannot call Write on values stored in the map because Write
// has a pointer receiver, and it's not possible to get a pointer
// to a value stored in a map.
//
//  sVals[1].Write("test")

sPtrs := map[int]*S{1: {"A"}}

// You can call both Read and Write if the map stores pointers,
// because pointers are intrinsically addressable.
sPtrs[1].Read()
sPtrs[1].Write("test")
```

Similarly, an interface can be satisfied by a pointer, even if the method has a
value receiver.

```go
type F interface {
  f()
}

type S1 struct{}

func (s S1) f() {}

type S2 struct{}

func (s *S2) f() {}

s1Val := S1{}
s1Ptr := &S1{}
s2Val := S2{}
s2Ptr := &S2{}

var i F
i = s1Val
i = s1Ptr
i = s2Ptr

// The following doesn't compile, since s2Val is a value, and there is no value receiver for f.
//   i = s2Val
```

See also [Effective Go's pointer and value receiver guidance](#effective-go-pointers-vs-values).

## Uber: Zero-value Mutexes are Valid

*Source: `src/mutex-zero-value.md` lines 1–88; rendered as `style.md` lines 275–362.*

The zero-value of `sync.Mutex` and `sync.RWMutex` is valid, so you almost
never need a pointer to a mutex.

**Bad** / **Good**

**Bad**

```go
mu := new(sync.Mutex)
mu.Lock()
```

**Good**

```go
var mu sync.Mutex
mu.Lock()
```

If you use a struct by pointer, then the mutex should be a non-pointer field on
it. Do not embed the mutex on the struct, even if the struct is not exported.

**Bad** / **Good**

**Bad**

```go
type SMap struct {
  sync.Mutex

  data map[string]string
}

func NewSMap() *SMap {
  return &SMap{
    data: make(map[string]string),
  }
}

func (m *SMap) Get(k string) string {
  m.Lock()
  defer m.Unlock()

  return m.data[k]
}
```

**Good**

```go
type SMap struct {
  mu sync.Mutex

  data map[string]string
}

func NewSMap() *SMap {
  return &SMap{
    data: make(map[string]string),
  }
}

func (m *SMap) Get(k string) string {
  m.mu.Lock()
  defer m.mu.Unlock()

  return m.data[k]
}
```

The `Mutex` field, and the `Lock` and `Unlock` methods are unintentionally part
of the exported API of `SMap`.

The mutex and its methods are implementation details of `SMap` hidden from its
callers.

## Uber: Copy Slices and Maps at Boundaries

*Source: `src/container-copy.md` lines 1–4; rendered as `style.md` lines 367–370.*
No source-provided good/bad pair in this section.

**Scope:** The receiving/returning rules protect against accidentally sharing mutable state. Effective Go's `File.Read` intentionally updates a caller-provided buffer. Do not mistake that explicit output contract for permission to retain aliases or return a mutable view of internal storage.

Slices and maps contain pointers to the underlying data so be wary of scenarios
when they need to be copied.

## Uber: Receiving Slices and Maps

*Source: `src/container-copy.md` lines 6–43; rendered as `style.md` lines 372–409.*

Keep in mind that users can modify a map or slice you received as an argument
if you store a reference to it.

**Bad** / **Good**

**Bad**

```go
func (d *Driver) SetTrips(trips []Trip) {
  d.trips = trips
}

trips := ...
d1.SetTrips(trips)

// Did you mean to modify d1.trips?
trips[0] = ...
```

**Good**

```go
func (d *Driver) SetTrips(trips []Trip) {
  d.trips = make([]Trip, len(trips))
  copy(d.trips, trips)
}

trips := ...
d1.SetTrips(trips)

// We can now modify trips[0] without affecting d1.trips.
trips[0] = ...
```

## Uber: Returning Slices and Maps

*Source: `src/container-copy.md` lines 51–101; rendered as `style.md` lines 417–467.*

Similarly, be wary of user modifications to maps or slices exposing internal
state.

**Bad** / **Good**

**Bad**

```go
type Stats struct {
  mu sync.Mutex
  counters map[string]int
}

// Snapshot returns the current stats.
func (s *Stats) Snapshot() map[string]int {
  s.mu.Lock()
  defer s.mu.Unlock()

  return s.counters
}

// snapshot is no longer protected by the mutex, so any
// access to the snapshot is subject to data races.
snapshot := stats.Snapshot()
```

**Good**

```go
type Stats struct {
  mu sync.Mutex
  counters map[string]int
}

func (s *Stats) Snapshot() map[string]int {
  s.mu.Lock()
  defer s.mu.Unlock()

  result := make(map[string]int, len(s.counters))
  for k, v := range s.counters {
    result[k] = v
  }
  return result
}

// Snapshot is now a copy.
snapshot := stats.Snapshot()
```

## Uber: Start Enums at One

*Source: `src/enum-start.md` lines 1–54; rendered as `style.md` lines 552–605.*

**Exception:** Reserve zero by default, not when the zero value is itself the desirable default. The separate `LogOutput` illustration is not part of the labeled `Operation` pair.

The standard way of introducing enumerations in Go is to declare a custom type
and a `const` group with `iota`. Since variables have a 0 default value, you
should usually start your enums on a non-zero value.

**Bad** / **Good**

**Bad**

```go
type Operation int

const (
  Add Operation = iota
  Subtract
  Multiply
)

// Add=0, Subtract=1, Multiply=2
```

**Good**

```go
type Operation int

const (
  Add Operation = iota + 1
  Subtract
  Multiply
)

// Add=1, Subtract=2, Multiply=3
```

There are cases where using the zero value makes sense, for example when the
zero value case is the desirable default behavior.

The original `LogOutput` example has no source-provided good/bad pair.

```go
type LogOutput int

const (
  LogToStdout LogOutput = iota
  LogToFile
  LogToRemote
)

// LogToStdout=0, LogToFile=1, LogToRemote=2
```

## Uber: Use `"time"` to handle time

*Source: `src/time.md` lines 1–18; rendered as `style.md` lines 609–624.*
No source-provided good/bad pair in this section.

Time is complicated. Incorrect assumptions often made about time include the
following.

1. A day has 24 hours
2. An hour has 60 minutes
3. A week has 7 days
4. A year has 365 days
5. These are only some of the incorrect assumptions about time.

For example, *1* means that adding 24 hours to a time instant will not always
yield a new calendar day.

Therefore, always use the `"time"` package when dealing with time because it
helps deal with these incorrect assumptions in a safer, more accurate manner.

## Uber: Use `time.Time` for instants of time

*Source: `src/time.md` lines 20–44; rendered as `style.md` lines 626–648.*

Use `time.Time` when dealing with instants of time, and the methods on
`time.Time` when comparing, adding, or subtracting time.

**Bad** / **Good**

**Bad**

```go
func isActive(now, start, stop int) bool {
  return start <= now && now < stop
}
```

**Good**

```go
func isActive(now, start, stop time.Time) bool {
  return (start.Before(now) || start.Equal(now)) && now.Before(stop)
}
```

## Uber: Use `time.Duration` for periods of time

*Source: `src/time.md` lines 49–99; rendered as `style.md` lines 653–698.*

Use `time.Duration` when dealing with periods of time.

**Bad** / **Good**

**Bad**

```go
func poll(delay int) {
  for {
    // ...
    time.Sleep(time.Duration(delay) * time.Millisecond)
  }
}

poll(10) // was it seconds or milliseconds?
```

**Good**

```go
func poll(delay time.Duration) {
  for {
    // ...
    time.Sleep(delay)
  }
}

poll(10*time.Second)
```

Going back to the example of adding 24 hours to a time instant, the method we
use to add time depends on intent. If we want the same time of the day, but on
the next calendar day, we should use `Time.AddDate`. However, if we want an
instant of time guaranteed to be 24 hours after the previous time, we should
use `Time.Add`.

```go
newDay := t.AddDate(0 /* years */, 0 /* months */, 1 /* days */)
maybeNewDay := t.Add(24 * time.Hour)
```

## Uber: Use `time.Time` and `time.Duration` with external systems

*Source: `src/time.md` lines 101–168; rendered as `style.md` lines 700–753.*

**Scope:** This concerns types and encodings at a system boundary, not a requirement to make a network request. The JSON instant is marshaled as RFC 3339 text and unmarshaled back by the time type's JSON methods.

Use `time.Duration` and `time.Time` in interactions with external systems when
possible. For example:

- Command-line flags: `flag` supports `time.Duration` via
  `time.ParseDuration`
- JSON: `encoding/json` supports encoding `time.Time` as an RFC 3339
  string via its `UnmarshalJSON` method
- SQL: `database/sql` supports converting `DATETIME` or `TIMESTAMP` columns
  into `time.Time` and back if the underlying driver supports it
- YAML: `gopkg.in/yaml.v2` supports `time.Time` as an RFC 3339 string, and
  `time.Duration` via `time.ParseDuration`.

When it is not possible to use `time.Duration` in these interactions, use
`int` or `float64` and include the unit in the name of the field.

For example, since `encoding/json` does not support `time.Duration`, the unit
is included in the name of the field.

**Bad** / **Good**

**Bad**

```go
// {"interval": 2}
type Config struct {
  Interval int `json:"interval"`
}
```

**Good**

```go
// {"intervalMillis": 2000}
type Config struct {
  IntervalMillis int `json:"intervalMillis"`
}
```

When it is not possible to use `time.Time` in these interactions, unless an
alternative is agreed upon, use `string` and format timestamps as defined in
RFC 3339. This format is used by default by `Time.UnmarshalText` and is
available for use in `Time.Format` and `time.Parse` via `time.RFC3339`.

Although this tends to not be a problem in practice, keep in mind that the
`"time"` package does not support parsing timestamps with leap seconds
(Go issue 8728), nor does it account for leap seconds in calculations (Go issue 15190). If
you compare two instants of time, the difference will not include the leap
seconds that may have occurred between those two instants.

## Uber: Handle Type Assertion Failures

*Source: `src/type-assert.md` lines 1–24; rendered as `style.md` lines 1132–1153.*

**Apply Uber in the overlap.** Effective Go sometimes uses one-result assertions. Use Uber's comma-ok rule; do not assume any exception from the old teaching cases.

The single return value form of a type assertion will panic on an incorrect
type. Therefore, always use the "comma ok" idiom.

**Bad** / **Good**

**Bad**

```go
t := i.(string)
```

**Good**

```go
t, ok := i.(string)
if !ok {
  // handle the error gracefully
}
```

## Uber: Avoid Mutable Globals

*Source: `src/global-mut.md` lines 1–73; rendered as `style.md` lines 1302–1374.*

Avoid mutating global variables, instead opting for dependency injection.
This applies to function pointers as well as other kinds of values.

**Bad** / **Good**

**Bad**

```go
// sign.go

var _timeNow = time.Now

func sign(msg string) string {
  now := _timeNow()
  return signWithTime(msg, now)
}
```

**Good**

```go
// sign.go

type signer struct {
  now func() time.Time
}

func newSigner() *signer {
  return &signer{
    now: time.Now,
  }
}

func (s *signer) Sign(msg string) string {
  now := s.now()
  return signWithTime(msg, now)
}
```

**Bad**

```go
// sign_test.go

func TestSign(t *testing.T) {
  oldTimeNow := _timeNow
  _timeNow = func() time.Time {
    return someFixedTime
  }
  defer func() { _timeNow = oldTimeNow }()

  assert.Equal(t, want, sign(give))
}
```

**Good**

```go
// sign_test.go

func TestSigner(t *testing.T) {
  s := newSigner()
  s.now = func() time.Time {
    return someFixedTime
  }

  assert.Equal(t, want, s.Sign(give))
}
```

## Uber: Avoid Embedding Types in Public Structs

*Source: `src/embed-public.md` lines 1–132; rendered as `style.md` lines 1379–1508.*

**Apply Uber in the overlap.** The original [Effective Go `Job` and `ReadWriter` examples](#effective-go-embedding) demonstrate method promotion and forwarding by embedding. Prefer a named logger field and selective methods when convenience would enlarge a public struct API. Embedding an interface within a struct can cause the same leak. Composing `Reader` and `Writer` inside another interface is still fine.

These embedded types leak implementation details, inhibit type evolution, and
obscure documentation.

Assuming you have implemented a variety of list types using a shared
`AbstractList`, avoid embedding the `AbstractList` in your concrete list
implementations.
Instead, hand-write only the methods to your concrete list that will delegate
to the abstract list.

```go
type AbstractList struct {}

// Add adds an entity to the list.
func (l *AbstractList) Add(e Entity) {
  // ...
}

// Remove removes an entity from the list.
func (l *AbstractList) Remove(e Entity) {
  // ...
}
```

**Bad** / **Good**

**Bad**

```go
// ConcreteList is a list of entities.
type ConcreteList struct {
  *AbstractList
}
```

**Good**

```go
// ConcreteList is a list of entities.
type ConcreteList struct {
  list *AbstractList
}

// Add adds an entity to the list.
func (l *ConcreteList) Add(e Entity) {
  l.list.Add(e)
}

// Remove removes an entity from the list.
func (l *ConcreteList) Remove(e Entity) {
  l.list.Remove(e)
}
```

Go allows type embedding as a compromise between inheritance and composition.
The outer type gets implicit copies of the embedded type's methods.
These methods, by default, delegate to the same method of the embedded
instance.

The struct also gains a field by the same name as the type.
So, if the embedded type is public, the field is public.
To maintain backward compatibility, every future version of the outer type must
keep the embedded type.

An embedded type is rarely necessary.
It is a convenience that helps you avoid writing tedious delegate methods.

Even embedding a compatible AbstractList *interface*, instead of the struct,
would offer the developer more flexibility to change in the future, but still
leak the detail that the concrete lists use an abstract implementation.

**Bad** / **Good**

**Bad**

```go
// AbstractList is a generalized implementation
// for various kinds of lists of entities.
type AbstractList interface {
  Add(Entity)
  Remove(Entity)
}

// ConcreteList is a list of entities.
type ConcreteList struct {
  AbstractList
}
```

**Good**

```go
// ConcreteList is a list of entities.
type ConcreteList struct {
  list AbstractList
}

// Add adds an entity to the list.
func (l *ConcreteList) Add(e Entity) {
  l.list.Add(e)
}

// Remove removes an entity from the list.
func (l *ConcreteList) Remove(e Entity) {
  l.list.Remove(e)
}
```

Either with an embedded struct or an embedded interface, the embedded type
places limits on the evolution of the type.

- Adding methods to an embedded interface is a breaking change.
- Removing methods from an embedded struct is a breaking change.
- Removing the embedded type is a breaking change.
- Replacing the embedded type, even with an alternative that satisfies the same
  interface, is a breaking change.

Although writing these delegate methods is tedious, the additional effort hides
an implementation detail, leaves more opportunities for change, and also
eliminates indirection for discovering the full List interface in
documentation.

## Uber: Avoid `init()`

*Source: `src/init.md` lines 1–116; rendered as `style.md` lines 1601–1714.*

**Apply Uber in the overlap.** Prefer explicit lifecycle setup and return errors for environment validation, instead of the environment-changing or fatal `init` sketch in Effective Go. Preserve initialization order and the exceptions below; environment access, I/O, and spontaneous goroutines are not routine `init` duties.

Avoid `init()` where possible. When `init()` is unavoidable or desirable, code
should attempt to:

1. Be completely deterministic, regardless of program environment or invocation.
2. Avoid depending on the ordering or side-effects of other `init()` functions.
   While `init()` ordering is well-known, code can change, and thus
   relationships between `init()` functions can make code brittle and
   error-prone.
3. Avoid accessing or manipulating global or environment state, such as machine
   information, environment variables, working directory, program
   arguments/inputs, etc.
4. Avoid I/O, including both filesystem, network, and system calls.

Code that cannot satisfy these requirements likely belongs as a helper to be
called as part of `main()` (or elsewhere in a program's lifecycle), or be
written as part of `main()` itself. In particular, libraries that are intended
to be used by other programs should take special care to be completely
deterministic and not perform "init magic".

**Bad** / **Good**

**Bad**

```go
type Foo struct {
    // ...
}

var _defaultFoo Foo

func init() {
    _defaultFoo = Foo{
        // ...
    }
}
```

**Good**

```go
var _defaultFoo = Foo{
    // ...
}

// or, better, for testability:

var _defaultFoo = defaultFoo()

func defaultFoo() Foo {
    return Foo{
        // ...
    }
}
```

**Bad**

```go
type Config struct {
    // ...
}

var _config Config

func init() {
    // Bad: based on current directory
    cwd, _ := os.Getwd()

    // Bad: I/O
    raw, _ := os.ReadFile(
        path.Join(cwd, "config", "config.yaml"),
    )

    yaml.Unmarshal(raw, &_config)
}
```

**Good**

```go
type Config struct {
    // ...
}

func loadConfig() Config {
    cwd, err := os.Getwd()
    // handle err

    raw, err := os.ReadFile(
        path.Join(cwd, "config", "config.yaml"),
    )
    // handle err

    var config Config
    yaml.Unmarshal(raw, &config)

    return config
}
```

Considering the above, some situations in which `init()` may be preferable or
necessary might include:

- Complex expressions that cannot be represented as single assignments.
- Pluggable hooks, such as `database/sql` dialects, encoding type registries, etc.
- Optimizations to Google Cloud Functions and other forms of deterministic
  precomputation.

## Uber: Use field tags in marshaled structs

*Source: `src/struct-tag.md` lines 1–47; rendered as `style.md` lines 1908–1954.*

Any struct field that is marshaled into JSON, YAML,
or other formats that support tag-based field naming
should be annotated with the relevant tag.

**Bad** / **Good**

**Bad**

```go
type Stock struct {
  Price int
  Name  string
}

bytes, err := json.Marshal(Stock{
  Price: 137,
  Name:  "UBER",
})
```

**Good**

```go
type Stock struct {
  Price int    `json:"price"`
  Name  string `json:"name"`
  // Safe to rename Name to Symbol.
}

bytes, err := json.Marshal(Stock{
  Price: 137,
  Name:  "UBER",
})
```

Rationale:
The serialized form of the structure is a contract between different systems.
Changes to the structure of the serialized form--including field names--break
this contract. Specifying field names inside tags makes the contract explicit,
and it guards against accidentally breaking the contract by refactoring or
renaming fields.

## Uber: Top-level Variable Declarations

*Source: `src/global-decl.md` lines 1–42; rendered as `style.md` lines 2802–2843.*

At the top level, use the standard `var` keyword. Do not specify the type,
unless it is not the same type as the expression.

**Bad** / **Good**

**Bad**

```go
var _s string = F()

func F() string { return "A" }
```

**Good**

```go
var _s = F()
// Since F already states that it returns a string, we don't need to specify
// the type again.

func F() string { return "A" }
```

Specify the type if the type of the expression does not match the desired type
exactly.

```go
type myError struct{}

func (myError) Error() string { return "error" }

func F() myError { return myError{} }

var _e error = F()
// F returns an object of type myError but we want error.
```

## Uber: Embedding in Structs

*Source: `src/struct-embed.md` lines 1–153; rendered as `style.md` lines 2896–3048.*

Embedded types should be at the top of the field list of a
struct, and there must be an empty line separating embedded fields from regular
fields.

**Bad** / **Good**

**Bad**

```go
type Client struct {
  version int
  http.Client
}
```

**Good**

```go
type Client struct {
  http.Client

  version int
}
```

Embedding should provide tangible benefit, like adding or augmenting
functionality in a semantically-appropriate way. It should do this with zero
adverse user-facing effects (see also: [Avoid Embedding Types in Public Structs](types-data.md#uber-avoid-embedding-types-in-public-structs)).

Exception: Mutexes should not be embedded, even on unexported types. See also: [Zero-value Mutexes are Valid](types-data.md#uber-zero-value-mutexes-are-valid).

Embedding **should not**:

- Be purely cosmetic or convenience-oriented.
- Make outer types more difficult to construct or use.
- Affect outer types' zero values. If the outer type has a useful zero value, it
  should still have a useful zero value after embedding the inner type.
- Expose unrelated functions or fields from the outer type as a side-effect of
  embedding the inner type.
- Expose unexported types.
- Affect outer types' copy semantics.
- Change the outer type's API or type semantics.
- Embed a non-canonical form of the inner type.
- Expose implementation details of the outer type.
- Allow users to observe or control type internals.
- Change the general behavior of inner functions through wrapping in a way that
  would reasonably surprise users.

Simply put, embed consciously and intentionally. A good litmus test is, "would
all of these exported inner methods/fields be added directly to the outer type";
if the answer is "some" or "no", don't embed the inner type - use a field
instead.

**Bad** / **Good**

**Bad**

```go
type A struct {
    // Bad: A.Lock() and A.Unlock() are
    //      now available, provide no
    //      functional benefit, and allow
    //      users to control details about
    //      the internals of A.
    sync.Mutex
}
```

**Good**

```go
type countingWriteCloser struct {
    // Good: Write() is provided at this
    //       outer layer for a specific
    //       purpose, and delegates work
    //       to the inner type's Write().
    io.WriteCloser

    count int
}

func (w *countingWriteCloser) Write(bs []byte) (int, error) {
    w.count += len(bs)
    return w.WriteCloser.Write(bs)
}
```

**Bad**

```go
type Book struct {
    // Bad: pointer changes zero value usefulness
    io.ReadWriter

    // other fields
}

// later

var b Book
b.Read(...)  // panic: nil pointer
b.String()   // panic: nil pointer
b.Write(...) // panic: nil pointer
```

**Good**

```go
type Book struct {
    // Good: has useful zero value
    bytes.Buffer

    // other fields
}

// later

var b Book
b.Read(...)  // ok
b.String()   // ok
b.Write(...) // ok
```

**Bad**

```go
type Client struct {
    sync.Mutex
    sync.WaitGroup
    bytes.Buffer
    url.URL
}
```

**Good**

```go
type Client struct {
    mtx sync.Mutex
    wg  sync.WaitGroup
    buf bytes.Buffer
    url url.URL
}
```

## Uber: Local Variable Declarations

*Source: `src/var-decl.md` lines 1–56; rendered as `style.md` lines 3053–3106.*

Short variable declarations (`:=`) should be used if a variable is being set to
some value explicitly.

**Bad** / **Good**

**Bad**

```go
var s = "foo"
```

**Good**

```go
s := "foo"
```

However, there are cases where the default value is clearer when the `var`
keyword is used. Declaring Empty Slices, for example.

**Bad** / **Good**

**Bad**

```go
func f(list []int) {
  filtered := []int{}
  for _, v := range list {
    if v > 10 {
      filtered = append(filtered, v)
    }
  }
}
```

**Good**

```go
func f(list []int) {
  var filtered []int
  for _, v := range list {
    if v > 10 {
      filtered = append(filtered, v)
    }
  }
}
```

## Uber: nil is a valid slice

*Source: `src/slice-nil.md` lines 1–95; rendered as `style.md` lines 3111–3205.*

`nil` is a valid slice of length 0. This means that,

- You should not return a slice of length zero explicitly. Return `nil`
  instead.

**Bad** / **Good**

**Bad**

```go
if x == "" {
  return []int{}
}
```

**Good**

```go
if x == "" {
  return nil
}
```

- To check if a slice is empty, always use `len(s) == 0`. Do not check for
  `nil`.

**Bad** / **Good**

**Bad**

```go
func isEmpty(s []string) bool {
  return s == nil
}
```

**Good**

```go
func isEmpty(s []string) bool {
  return len(s) == 0
}
```

- The zero value (a slice declared with `var`) is usable immediately without
  `make()`.

**Bad** / **Good**

**Bad**

```go
nums := []int{}
// or, nums := make([]int)

if add1 {
  nums = append(nums, 1)
}

if add2 {
  nums = append(nums, 2)
}
```

**Good**

```go
var nums []int

if add1 {
  nums = append(nums, 1)
}

if add2 {
  nums = append(nums, 2)
}
```

Remember that, while it is a valid slice, a nil slice is not equivalent to an
allocated slice of length 0 - one is nil and the other is not - and the two may
be treated differently in different situations (such as serialization).

## Uber: Use Field Names to Initialize Structs

*Source: `src/struct-field-key.md` lines 1–41; rendered as `style.md` lines 3386–3424.*

You should almost always specify field names when initializing structs. This is
now enforced by `go vet`.

**Bad** / **Good**

**Bad**

```go
k := User{"John", "Doe", true}
```

**Good**

```go
k := User{
    FirstName: "John",
    LastName: "Doe",
    Admin: true,
}
```

Exception: Field names *may* be omitted in test tables when there are 3 or
fewer fields.

```go
tests := []struct{
  op Operation
  want string
}{
  {Add, "add"},
  {Subtract, "subtract"},
}
```

## Uber: Omit Zero Value Fields in Structs

*Source: `src/struct-field-zero.md` lines 1–48; rendered as `style.md` lines 3426–3473.*

When initializing structs with field names, omit fields that have zero values
unless they provide meaningful context. Otherwise, let Go set these to zero
values automatically.

**Bad** / **Good**

**Bad**

```go
user := User{
  FirstName: "John",
  LastName: "Doe",
  MiddleName: "",
  Admin: false,
}
```

**Good**

```go
user := User{
  FirstName: "John",
  LastName: "Doe",
}
```

This helps reduce noise for readers by omitting values that are default in
that context. Only meaningful values are specified.

Include zero values where field names provide meaningful context. For example,
test cases in [Test Tables](style.md#uber-test-tables) can benefit from names of fields
even when they are zero-valued.

```go
tests := []struct{
  give string
  want int
}{
  {give: "0", want: 0},
  // ...
}
```

## Uber: Use `var` for Zero Value Structs

*Source: `src/struct-zero.md` lines 1–28; rendered as `style.md` lines 3475–3500.*

When all the fields of a struct are omitted in a declaration, use the `var`
form to declare the struct.

**Bad** / **Good**

**Bad**

```go
user := User{}
```

**Good**

```go
var user User
```

This differentiates zero valued structs from those with non-zero fields
similar to the distinction created for [map initialization](types-data.md#uber-initializing-maps), and matches how
we prefer to [declare empty slices](#uber-nil-is-a-valid-slice).

## Uber: Initializing Struct References

*Source: `src/struct-pointer.md` lines 1–25; rendered as `style.md` lines 3502–3526.*

Use `&T{}` instead of `new(T)` when initializing struct references so that it
is consistent with the struct initialization.

**Bad** / **Good**

**Bad**

```go
sval := T{Name: "foo"}

// inconsistent
sptr := new(T)
sptr.Name = "bar"
```

**Good**

```go
sval := T{Name: "foo"}

sptr := &T{Name: "bar"}
```

## Uber: Initializing Maps

*Source: `src/map-init.md` lines 1–80; rendered as `style.md` lines 3531–3610.*

Prefer `make(..)` for empty maps, and maps populated
programmatically. This makes map initialization visually
distinct from declaration, and it makes it easy to add size
hints later if available.

**Bad** / **Good**

**Bad**

```go
var (
  // m1 is safe to read and write;
  // m2 will panic on writes.
  m1 = map[T1]T2{}
  m2 map[T1]T2
)
```

**Good**

```go
var (
  // m1 is safe to read and write;
  // m2 will panic on writes.
  m1 = make(map[T1]T2)
  m2 map[T1]T2
)
```

Declaration and initialization are visually similar.

Declaration and initialization are visually distinct.

Where possible, provide capacity hints when initializing
maps with `make()`. See
[Specifying Map Capacity Hints](concurrency-performance.md#uber-specifying-map-capacity-hints)
for more information.

On the other hand, if the map holds a fixed list of elements,
use map literals to initialize the map.

**Bad** / **Good**

**Bad**

```go
m := make(map[T1]T2, 3)
m[k1] = v1
m[k2] = v2
m[k3] = v3
```

**Good**

```go
m := map[T1]T2{
  k1: v1,
  k2: v2,
  k3: v3,
}
```

The basic rule of thumb is to use map literals when adding a fixed set of
elements at initialization time, otherwise use `make` (and specify a size hint
if available).

## Uber: Functional Options

*Source: `src/functional-option.md` lines 1–154; rendered as `style.md` lines 3926–4076.*

Functional options is a pattern in which you declare an opaque `Option` type
that records information in some internal struct. You accept a variadic number
of these options and act upon the full information recorded by the options on
the internal struct.

Use this pattern for optional arguments in constructors and other public APIs
that you foresee needing to expand, especially if you already have three or
more arguments on those functions.

**Bad** / **Good**

**Bad**

```go
// package db

func Open(
  addr string,
  cache bool,
  logger *zap.Logger
) (*Connection, error) {
  // ...
}
```

**Good**

```go
// package db

type Option interface {
  // ...
}

func WithCache(c bool) Option {
  // ...
}

func WithLogger(log *zap.Logger) Option {
  // ...
}

// Open creates a connection.
func Open(
  addr string,
  opts ...Option,
) (*Connection, error) {
  // ...
}
```

The cache and logger parameters must always be provided, even if the user
wants to use the default.

**Bad**

```go
db.Open(addr, db.DefaultCache, zap.NewNop())
db.Open(addr, db.DefaultCache, log)
db.Open(addr, false /* cache */, zap.NewNop())
db.Open(addr, false /* cache */, log)
```

Options are provided only if needed.

**Good**

```go
db.Open(addr)
db.Open(addr, db.WithLogger(log))
db.Open(addr, db.WithCache(false))
db.Open(
  addr,
  db.WithCache(false),
  db.WithLogger(log),
)
```

Our suggested way of implementing this pattern is with an `Option` interface
that holds an unexported method, recording options on an unexported `options`
struct.

```go
type options struct {
  cache  bool
  logger *zap.Logger
}

type Option interface {
  apply(*options)
}

type cacheOption bool

func (c cacheOption) apply(opts *options) {
  opts.cache = bool(c)
}

func WithCache(c bool) Option {
  return cacheOption(c)
}

type loggerOption struct {
  Log *zap.Logger
}

func (l loggerOption) apply(opts *options) {
  opts.logger = l.Log
}

func WithLogger(log *zap.Logger) Option {
  return loggerOption{Log: log}
}

// Open creates a connection.
func Open(
  addr string,
  opts ...Option,
) (*Connection, error) {
  options := options{
    cache:  defaultCache,
    logger: zap.NewNop(),
  }

  for _, o := range opts {
    o.apply(&options)
  }

  // ...
}
```

Note that there's a method of implementing this pattern with closures but we
believe that the pattern above provides more flexibility for authors and is
easier to debug and test for users. In particular, it allows options to be
compared against each other in tests and mocks, versus closures where this is
impossible. Further, it lets options implement other interfaces, including
`fmt.Stringer` which allows for user-readable string representations of the
options.

The original identifies related discussions of self-referential functions and functional options for friendly APIs. The implementation and trade-offs needed here are above.

## Effective Go: Redeclaration and reassignment

*Source: `_content/doc/effective_go.html` lines 455–508.*
No source-provided good/bad pair in this section.

The final [Effective Go `if` example](functions-errors.md#effective-go-if) demonstrates a detail of the `:=` short declaration. The declaration that calls `os.Open` reads:

```go
f, err := os.Open(name)
```

This statement declares two variables, `f` and `err`. A few lines later, the call to `f.Stat` reads,

```go
d, err := f.Stat()
```

which looks as if it declares `d` and `err`. Notice, though, that `err` appears in both statements. This duplication is legal: `err` is declared by the first statement, but only re-assigned in the second. This means that the call to `f.Stat` uses the existing `err` variable declared above, and just gives it a new value.

In a `:=` declaration a variable `v` may appear even if it has already been declared, provided:

- this declaration is in the same scope as the existing declaration of `v` (if `v` is already declared in an outer scope, the declaration will create a new variable §),

- the corresponding value in the initialization is assignable to `v`, and

- there is at least one other variable that is created by the declaration.

This unusual property is pure pragmatism, making it easy to use a single `err` value, for example, in a long `if-else` chain. You'll see it used often.

§ It's worth noting here that in Go the scope of function parameters and return values is the
same as the function body, even though they appear lexically outside the braces that enclose the
body.

## Effective Go: Data

*Source: `_content/doc/effective_go.html` lines 989–989.*
No source-provided good/bad pair in this section.

## Effective Go: Allocation with `new`

*Source: `_content/doc/effective_go.html` lines 991–1050.*
No source-provided good/bad pair in this section.

**Scope:** Uber prefers `&T{}` for a struct pointer and `var` for a zero struct value. The allocation semantics explained here still apply; the pinned Effective Go update explicitly places expression-form `new` in Go 1.26 and later.

Go has two allocation primitives, the built-in functions `new` and `make`. They do different things and apply to different types, which can be confusing, but the rules are simple. Let's talk about `new` first. It's a built-in function that allocates memory, but unlike its namesakes in some other languages it does not initialize the memory, it only zeros it. That is, `new(T)` allocates zeroed storage for a new variable of type `T` and returns its address, a value of type `*T`. In Go terminology, it returns a pointer to a newly allocated zero value of type `T`.

Starting with Go 1.26, `new` also accepts an (value) expression as an argument, which specifies the initial value of the variable. For example, `new(int64(300))` allocates a new variable of type `int64`, initialized to 300, and returns its address.

Since the memory returned by `new` is zeroed, it's helpful to arrange when designing your data structures that the zero value of each type can be used without further initialization. This means a user of the data structure can create one with `new` and get right to work. For example, the documentation for `bytes.Buffer` states that "the zero value for `Buffer` is an empty buffer ready to use." Similarly, `sync.Mutex` does not have an explicit constructor or `Init` method. Instead, the zero value for a `sync.Mutex` is defined to be an unlocked mutex.

The zero-value-is-useful property works transitively. Consider this type declaration.

```go
type SyncedBuffer struct {
    lock    sync.Mutex
    buffer  bytes.Buffer
}
```

Values of type `SyncedBuffer` are also ready to use immediately upon allocation or just declaration. In the next snippet, both `p` and `v` will work correctly without further arrangement.

```go
p := new(SyncedBuffer)  // type *SyncedBuffer
var v SyncedBuffer      // type  SyncedBuffer
```

## Effective Go: Constructors and composite literals

*Source: `_content/doc/effective_go.html` lines 1052–1131.*
No source-provided good/bad pair in this section.

**Apply Uber's literal preferences.** The positional `NewFile` literal is a teaching stage; prefer the later keyed form. Uber permits omission of names for test-table structs of three or fewer fields; keep meaningful zeros. `new(T)` and `&T{}` can both produce a pointer to a zero struct; Uber chooses the literal spelling.

Sometimes the zero value isn't good enough and an initializing constructor is necessary, as in this example derived from package `os`.

```go
func NewFile(fd int, name string) *File {
    if fd < 0 {
        return nil
    }
    f := new(File)
    f.fd = fd
    f.name = name
    f.dirinfo = nil
    f.nepipe = 0
    return f
}
```

There's a lot of boilerplate in there. We can simplify it using a composite literal, which is an
expression that creates a new instance each time it is evaluated.

```go
func NewFile(fd int, name string) *File {
    if fd < 0 {
        return nil
    }
    f := File{fd, name, nil, 0}
    return &f
}
```

Note that, unlike in C, it's perfectly OK to return the address of a local variable; the storage
associated with the variable survives after the function returns. In fact, taking the address of
a composite literal allocates a fresh instance each time it is evaluated, so we can combine
these last two lines.

```go
    return &File{fd, name, nil, 0}
```

The fields of a composite literal are laid out in order and must all be present. However, by labeling the elements explicitly as field`:`value pairs, the initializers can appear in any order, with the missing ones left as their respective zero values. Thus we could say

```go
    return &File{fd: fd, name: name}
```

As a limiting case, if a composite literal contains no fields at all, it creates a zero value for the type. The expressions `new(File)` and `&File{}` are equivalent.

Composite literals can also be created for arrays, slices, and maps, with the field labels being indices or map keys as appropriate. In these examples, the initializations work regardless of the values of `Enone`, `Eio`, and `Einval`, as long as they are distinct.

```go
a := [...]string   {Enone: "no error", Eio: "Eio", Einval: "invalid argument"}
s := []string      {Enone: "no error", Eio: "Eio", Einval: "invalid argument"}
m := map[int]string{Enone: "no error", Eio: "Eio", Einval: "invalid argument"}
```

## Effective Go: Allocation with `make`

*Source: `_content/doc/effective_go.html` lines 1133–1190.*
No source-provided good/bad pair in this section.

**Scope:** The preparation needed for map insertion or channel communication should not be generalized to all slice operations. A nil slice is valid; its length and capacity are zero, and it can be appended to. Serialization can distinguish nil from an allocated empty slice.

Back to allocation. The built-in function `make(T, `args`)` serves a purpose different from `new(T)`. It creates slices, maps, and channels only, and it returns an initialized (not zeroed) value of type `T` (not `*T`). The reason for the distinction is that these three types represent, under the covers, references to data structures that must be initialized before use. A slice, for example, is a three-item descriptor containing a pointer to the data (inside an array), the length, and the capacity, and until those items are initialized, the slice is `nil`. For slices, maps, and channels, `make` initializes the internal data structure and prepares the value for use. For instance,

```go
make([]int, 10, 100)
```

allocates an array of 100 ints and then creates a slice structure with length 10 and a capacity of 100 pointing at the first 10 elements of the array. (When making a slice, the capacity can be omitted; see [slices](#effective-go-slices) for more information.) In contrast, `new([]int)` returns a pointer to a newly allocated, zeroed slice structure, that is, a pointer to a `nil` slice value.

These examples illustrate the difference between `new` and `make`.

```go
var p *[]int = new([]int)       // allocates slice structure; *p == nil; rarely useful
var v  []int = make([]int, 100) // the slice v now refers to a new array of 100 ints

// Unnecessarily complex:
var p *[]int = new([]int)
*p = make([]int, 100, 100)

// Idiomatic:
v := make([]int, 100)
```

Remember that `make` applies only to maps, slices and channels and does not return a pointer. To obtain an explicit pointer allocate with `new` or take the address of a variable explicitly.

## Effective Go: Arrays

*Source: `_content/doc/effective_go.html` lines 1192–1238.*
No source-provided good/bad pair in this section.

Arrays are useful when planning the detailed layout of memory and sometimes can help avoid
allocation, but primarily they are a building block for slices, the subject of the next section.
To lay the foundation for that topic, here are a few words about arrays.

There are major differences between the ways arrays work in Go and C. In Go,

- Arrays are values. Assigning one array to another copies all the elements.

- In particular, if you pass an array to a function, it will receive a copy of the array, not a
pointer to it.

- The size of an array is part of its type. The types `[10]int` and `[20]int` are distinct.

The value property can be useful but also expensive; if you want C-like behavior and efficiency,
you can pass a pointer to the array.

```go
func Sum(a *[3]float64) (sum float64) {
    for _, v := range *a {
        sum += v
    }
    return
}

array := [...]float64{7.0, 8.5, 9.1}
x := Sum(&array)  // Note the explicit address-of operator
```

But even this style isn't idiomatic Go. Use slices instead.

## Effective Go: Slices

*Source: `_content/doc/effective_go.html` lines 1240–1325.*
No source-provided good/bad pair in this section.

Slices wrap arrays to give a more general, powerful, and convenient interface to sequences of
data. Except for items with explicit dimension such as transformation matrices, most array
programming in Go is done with slices rather than simple arrays.

Slices hold references to an underlying array, and if you assign one slice to another, both refer to the same array. If a function takes a slice argument, changes it makes to the elements of the slice will be visible to the caller, analogous to passing a pointer to the underlying array. A `Read` function can therefore accept a slice argument rather than a pointer and a count; the length within the slice sets an upper limit of how much data to read. Here is the signature of the `Read` method of the `File` type in package `os`:

```go
func (f *File) Read(buf []byte) (n int, err error)
```

The method returns the number of bytes read and an error value, if any. To read into the first 32 bytes of a larger buffer `buf`, slice (here used as a verb) the buffer.

```go
    n, err := f.Read(buf[0:32])
```

Such slicing is common and efficient. In fact, leaving efficiency aside for the moment, the
following snippet would also read the first 32 bytes of the buffer.

```go
    var n int
    var err error
    for i := 0; i < 32; i++ {
        nbytes, e := f.Read(buf[i:i+1])  // Read one byte.
        n += nbytes
        if nbytes == 0 || e != nil {
            err = e
            break
        }
    }
```

The length of a slice may be changed as long as it still fits within the limits of the underlying array; just assign it to a slice of itself. The capacity of a slice, accessible by the built-in function `cap`, reports the maximum length the slice may assume. Here is a function to append data to a slice. If the data exceeds the capacity, the slice is reallocated. The resulting slice is returned. The function uses the fact that `len` and `cap` are legal when applied to the `nil` slice, and return 0.

```go
func Append(slice, data []byte) []byte {
    l := len(slice)
    if l + len(data) > cap(slice) {  // reallocate
        // Allocate double what's needed, for future growth.
        newSlice := make([]byte, (l+len(data))*2)
        // The copy function is predeclared and works for any slice type.
        copy(newSlice, slice)
        slice = newSlice
    }
    slice = slice[0:l+len(data)]
    copy(slice[l:], data)
    return slice
}
```

We must return the slice afterwards because, although `Append` can modify the elements of `slice`, the slice itself (the run-time data structure holding the pointer, length, and capacity) is passed by value.

The idea of appending to a slice is so useful it's captured by the `append` built-in function. To understand that function's design, though, we need a little more information, so we'll return to it later.

## Effective Go: Two-dimensional slices

*Source: `_content/doc/effective_go.html` lines 1327–1391.*
No source-provided good/bad pair in this section.

Go's arrays and slices are one-dimensional. To create the equivalent of a 2D array or slice, it
is necessary to define an array-of-arrays or slice-of-slices, like this:

```go
type Transform [3][3]float64  // A 3x3 array, really an array of arrays.
type LinesOfText [][]byte     // A slice of byte slices.
```

Because slices are variable-length, it is possible to have each inner slice be a different length. That can be a common situation, as in our `LinesOfText` example: each line has an independent length.

```go
text := LinesOfText{
    []byte("Now is the time"),
    []byte("for all good gophers"),
    []byte("to bring some fun to the party."),
}
```

Sometimes it's necessary to allocate a 2D slice, a situation that can arise when processing scan
lines of pixels, for instance. There are two ways to achieve this. One is to allocate each slice
independently; the other is to allocate a single array and point the individual slices into it.
Which to use depends on your application. If the slices might grow or shrink, they should be
allocated independently to avoid overwriting the next line; if not, it can be more efficient to
construct the object with a single allocation. For reference, here are sketches of the two
methods. First, a line at a time:

```go
// Allocate the top-level slice.
picture := make([][]uint8, YSize) // One row per unit of y.
// Loop over the rows, allocating the slice for each row.
for i := range picture {
    picture[i] = make([]uint8, XSize)
}
```

And now as one allocation, sliced into lines:

```go
// Allocate the top-level slice, the same as before.
picture := make([][]uint8, YSize) // One row per unit of y.
// Allocate one large slice to hold all the pixels.
pixels := make([]uint8, XSize*YSize) // Has type []uint8 even though picture is [][]uint8.
// Loop over the rows, slicing each row from the front of the remaining pixels slice.
for i := range picture {
    picture[i], pixels = pixels[:XSize], pixels[XSize:]
}
```

## Effective Go: Maps

*Source: `_content/doc/effective_go.html` lines 1393–1498.*
No source-provided good/bad pair in this section.

**Context:** The original map example uses an unprefixed global; apply Uber's unexported-global naming convention. The warning followed by a usable fallback in `offset` is log-and-degrade, not log-and-return.

Maps are a convenient and powerful built-in data structure that associate values of one type
(the key) with values of another type (the element or value). The key can be of any type for
which the equality operator is defined, such as integers, floating point and complex numbers,
strings, pointers, interfaces (as long as the dynamic type supports equality), structs and
arrays. Slices cannot be used as map keys, because equality is not defined on them. Like slices,
maps hold references to an underlying data structure. If you pass a map to a function that
changes the contents of the map, the changes will be visible in the caller.

Maps can be constructed using the usual composite literal syntax with colon-separated key-value
pairs, so it's easy to build them during initialization.

```go
var timeZone = map[string]int{
    "UTC":  0*60*60,
    "EST": -5*60*60,
    "CST": -6*60*60,
    "MST": -7*60*60,
    "PST": -8*60*60,
}
```

Assigning and fetching map values looks syntactically just like doing the same for arrays and
slices except that the index doesn't need to be an integer.

```go
offset := timeZone["EST"]
```

An attempt to fetch a map value with a key that is not present in the map will return the zero value for the type of the entries in the map. For instance, if the map contains integers, looking up a non-existent key will return `0`. A set can be implemented as a map with value type `bool`. Set the map entry to `true` to put the value in the set, and then test it by simple indexing.

```go
attended := map[string]bool{
    "Ann": true,
    "Joe": true,
    ...
}

if attended[person] { // will be false if person is not in the map
    fmt.Println(person, "was at the meeting")
}
```

Sometimes you need to distinguish a missing entry from a zero value. Is there an entry for `"UTC"` or is that 0 because it's not in the map at all? You can discriminate with a form of multiple assignment.

```go
var seconds int
var ok bool
seconds, ok = timeZone[tz]
```

For obvious reasons this is called the “comma ok” idiom. In this example, if `tz` is present, `seconds` will be set appropriately and `ok` will be true; if not, `seconds` will be set to zero and `ok` will be false. Here's a function that puts it together with a nice error report:

```go
func offset(tz string) int {
    if seconds, ok := timeZone[tz]; ok {
        return seconds
    }
    log.Println("unknown time zone:", tz)
    return 0
}
```

To test for presence in the map without worrying about the actual value, you can use the blank identifier (`_`) in place of the usual variable for the value.

```go
_, present := timeZone[tz]
```

To delete a map entry, use the `delete` built-in function, whose arguments are the map and the key to be deleted. It's safe to do this even if the key is already absent from the map.

```go
delete(timeZone, "PDT")  // Now on Standard Time
```

## Effective Go: Append

*Source: `_content/doc/effective_go.html` lines 1722–1770.*
No source-provided good/bad pair in this section.

**Historical context:** The blanket claim about a function whose result type is determined by the caller's argument predates generics. The special built-in `append` language behavior taught here is a distinct point.

Now we have the missing piece we needed to explain the design of the `append` built-in function. The signature of `append` is different from our custom `Append` function above. Schematically, it's like this:

```go
func append(slice []T, elements ...T) []T
```

where T is a placeholder for any given type. You can't actually write a function in Go where the type `T` is determined by the caller. That's why `append` is built in: it needs support from the compiler.

What `append` does is append the elements to the end of the slice and return the result. The result needs to be returned because, as with our hand-written `Append`, the underlying array may change. This simple example

```go
x := []int{1,2,3}
x = append(x, 4, 5, 6)
fmt.Println(x)
```

prints `[1 2 3 4 5 6]`. So `append` works a little like `Printf`, collecting an arbitrary number of arguments.

But what if we wanted to do what our `Append` does and append a slice to a slice? Easy: use `...` at the call site, just as we did in the call to `Output` in [Effective Go: Printing](style.md#effective-go-printing). This snippet produces identical output to the one above.

```go
x := []int{1,2,3}
y := []int{4,5,6}
x = append(x, y...)
fmt.Println(x)
```

Without that `...`, it wouldn't compile because the types would be wrong; `y` is not of type `int`.

## Effective Go: Initialization

*Source: `_content/doc/effective_go.html` lines 1772–1780.*
No source-provided good/bad pair in this section.

Although it doesn't look superficially very different from initialization in C or C++,
initialization in Go is more powerful. Complex structures can be built during initialization and
the ordering issues among initialized objects, even among different packages, are handled
correctly.

## Effective Go: Constants

*Source: `_content/doc/effective_go.html` lines 1782–1826.*
No source-provided good/bad pair in this section.

Constants in Go are just that—constant. They are created at compile time, even when defined as locals in functions, and can only be numbers, characters (runes), strings or booleans. Because of the compile-time restriction, the expressions that define them must be constant expressions, evaluatable by the compiler. For instance, `1<<3` is a constant expression, while `math.Sin(math.Pi/4)` is not because the function call to `math.Sin` needs to happen at run time.

In Go, enumerated constants are created using the `iota` enumerator. Since `iota` can be part of an expression and expressions can be implicitly repeated, it is easy to build intricate sets of values.

```go
type ByteSize float64

const (
    _           = iota // ignore first value by assigning to blank identifier
    KB ByteSize = 1 << (10 * iota)
    MB
    GB
    TB
    PB
    EB
    ZB
    YB
)
```

The ability to attach a method such as `String` to any user-defined type makes it possible for arbitrary values to format themselves automatically for printing. Although you'll see it most often applied to structs, this technique is also useful for scalar types such as floating-point types like `ByteSize`.

```go
func (b ByteSize) String() string {
    switch {
    case b >= YB:
        return fmt.Sprintf("%.2fYB", b/YB)
    case b >= ZB:
        return fmt.Sprintf("%.2fZB", b/ZB)
    case b >= EB:
        return fmt.Sprintf("%.2fEB", b/EB)
    case b >= PB:
        return fmt.Sprintf("%.2fPB", b/PB)
    case b >= TB:
        return fmt.Sprintf("%.2fTB", b/TB)
    case b >= GB:
        return fmt.Sprintf("%.2fGB", b/GB)
    case b >= MB:
        return fmt.Sprintf("%.2fMB", b/MB)
    case b >= KB:
        return fmt.Sprintf("%.2fKB", b/KB)
    }
    return fmt.Sprintf("%.2fB", b)
}
```

The expression `YB` prints as `1.00YB`, while `ByteSize(1e13)` prints as `9.09TB`.

The use here of `Sprintf` to implement `ByteSize`'s `String` method is safe (avoids recurring indefinitely) not because of a conversion but because it calls `Sprintf` with `%f`, which is not a string format: `Sprintf` will only call the `String` method when it wants a string, and `%f` wants a floating-point value.

## Effective Go: Variables

*Source: `_content/doc/effective_go.html` lines 1828–1840.*
No source-provided good/bad pair in this section.

**Apply Uber in the overlap.** The environment-backed initializers below illustrate evaluation, not the recommended place for mutable environment-dependent setup. Prefer injection or explicit setup and Uber's naming rules for unexported globals.

Variables can be initialized just like constants but the initializer can be a general expression
computed at run time.

```go
var (
    home   = os.Getenv("HOME")
    user   = os.Getenv("USER")
    gopath = os.Getenv("GOPATH")
)
```

## Effective Go: The init function

*Source: `_content/doc/effective_go.html` lines 1842–1873.*
No source-provided good/bad pair in this section.

**Apply Uber in the overlap.** Keep the initialization-order explanation, but use explicit setup with returned errors for routine environment checks. Fatal exits belong in `main`. Uber permits awkward or complex initialization, plug-in registration, and deterministic precomputation as qualified exceptions.

Finally, each source file can define its own niladic `init` function to set up whatever state is required. (Actually each file can have multiple `init` functions.) And finally means finally: `init` is called after all the variable declarations in the package have evaluated their initializers, and those are evaluated only after all the imported packages have been initialized.

Besides initializations that cannot be expressed as declarations, a common use of `init` functions is to verify or repair correctness of the program state before real execution begins.

```go
func init() {
    if user == "" {
        log.Fatal("$USER not set")
    }
    if home == "" {
        home = "/home/" + user
    }
    if gopath == "" {
        gopath = home + "/go"
    }
    // gopath may be overridden by --gopath flag on command line.
    flag.StringVar(&gopath, "gopath", gopath, "override default GOPATH")
}
```

## Effective Go: Methods

*Source: `_content/doc/effective_go.html` lines 1875–1875.*
No source-provided good/bad pair in this section.

## Effective Go: Pointers vs. Values

*Source: `_content/doc/effective_go.html` lines 1877–1954.*
No source-provided good/bad pair in this section.

**Together:** Calling a pointer-receiver method on an addressable value is shorthand. Putting a value in an interface does not use that shorthand. For a mutex field, prefer a named, non-pointer field with a valid zero value.

As we saw with `ByteSize`, methods can be defined for any named type (except a pointer or an interface); the receiver does not have to be a struct.

In [the discussion of slices](#effective-go-slices), we wrote an `Append` function. We can define it as a method on slices instead. To do this, we first declare a named type to which we can bind the method, and then make the receiver for the method a value of that type.

```go
type ByteSlice []byte

func (slice ByteSlice) Append(data []byte) []byte {
    // Body exactly the same as the Append function defined above.
}
```

This still requires the method to return the updated slice. We can eliminate that clumsiness by redefining the method to take a pointer to a `ByteSlice` as its receiver, so the method can overwrite the caller's slice.

```go
func (p *ByteSlice) Append(data []byte) {
    slice := *p
    // Body as above, without the return.
    *p = slice
}
```

In fact, we can do even better. If we modify our function so it looks like a standard `Write` method, like this,

```go
func (p *ByteSlice) Write(data []byte) (n int, err error) {
    slice := *p
    // Again as above.
    *p = slice
    return len(data), nil
}
```

then the type `*ByteSlice` satisfies the standard interface `io.Writer`, which is handy. For instance, we can print into one.

```go
    var b ByteSlice
    fmt.Fprintf(&b, "This hour has %d days\n", 7)
```

We pass the address of a `ByteSlice` because only `*ByteSlice` satisfies `io.Writer`. The rule about pointers vs. values for receivers is that value methods can be invoked on pointers and values, but pointer methods can only be invoked on pointers.

This rule arises because pointer methods can modify the receiver; invoking them on a value would cause the method to receive a copy of the value, so any modifications would be discarded. The language therefore disallows this mistake. There is a handy exception, though. When the value is addressable, the language takes care of the common case of invoking a pointer method on a value by inserting the address operator automatically. In our example, the variable `b` is addressable, so we can call its `Write` method with just `b.Write`. The compiler will rewrite that to `(&b).Write` for us.

By the way, the idea of using `Write` on a slice of bytes is central to the implementation of `bytes.Buffer`.

## Effective Go: Interfaces and other types

*Source: `_content/doc/effective_go.html` lines 1956–1956.*
No source-provided good/bad pair in this section.

## Effective Go: Interfaces

*Source: `_content/doc/effective_go.html` lines 1958–1979.*
No source-provided good/bad pair in this section.

Interfaces in Go provide a way to specify the behavior of an object: if something can do this, then it can be used here. We've seen a couple of simple examples already; custom printers can be implemented by a `String` method while `Fprintf` can generate output to anything with a `Write` method. Interfaces with only one or two methods are common in Go code, and are usually given a name derived from the method, such as `io.Writer` for something that implements `Write`.

A type can implement multiple interfaces. For instance, a collection can be sorted by the routines in package `sort` if it implements `sort.Interface`, which contains `Len()`, `Less(i, j int) bool`, and `Swap(i, j int)`, and it could also have a custom formatter. In this contrived example `Sequence` satisfies both.

```go
type Sequence []int

// Methods required by sort.Interface.
func (s Sequence) Len() int {
    return len(s)
}
func (s Sequence) Less(i, j int) bool {
    return s[i] < s[j]
}
func (s Sequence) Swap(i, j int) {
    s[i], s[j] = s[j], s[i]
}

// Copy returns a copy of the Sequence.
func (s Sequence) Copy() Sequence {
    copy := make(Sequence, 0, len(s))
    return append(copy, s...)
}

// Method for printing - sorts the elements before printing.
func (s Sequence) String() string {
    s = s.Copy() // Make a copy; don't overwrite argument.
    sort.Sort(s)
    str := "["
    for i, elem := range s { // Loop is O(N²); will fix that in next example.
        if i > 0 {
            str += " "
        }
        str += fmt.Sprint(elem)
    }
    return str + "]"
}
```

## Effective Go: Conversions

*Source: `_content/doc/effective_go.html` lines 1981–2030.*
No source-provided good/bad pair in this section.

The `String` method of `Sequence` is recreating the work that `Sprint` already does for slices. (It also has complexity O(N²), which is poor.) We can share the effort (and also speed it up) if we convert the `Sequence` to a plain `[]int` before calling `Sprint`.

```go
func (s Sequence) String() string {
    s = s.Copy()
    sort.Sort(s)
    return fmt.Sprint([]int(s))
}
```

This method is another example of the conversion technique for calling `Sprintf` safely from a `String` method. Because the two types (`Sequence` and `[]int`) are the same if we ignore the type name, it's legal to convert between them. The conversion doesn't create a new value, it just temporarily acts as though the existing value has a new type. (There are other legal conversions, such as from integer to floating point, that do create a new value.)

It's an idiom in Go programs to convert the type of an expression to access a different set of methods. As an example, we could use the existing type `sort.IntSlice` to reduce the entire example to this:

```go
type Sequence []int

// Method for printing - sorts the elements before printing
func (s Sequence) String() string {
    s = s.Copy()
    sort.IntSlice(s).Sort()
    return fmt.Sprint([]int(s))
}
```

Now, instead of having `Sequence` implement multiple interfaces (sorting and printing), we're using the ability of a data item to be converted to multiple types (`Sequence`, `sort.IntSlice` and `[]int`), each of which does some part of the job. That's more unusual in practice but can be effective.

## Effective Go: Interface conversions and type assertions

*Source: `_content/doc/effective_go.html` lines 2032–2116.*
No source-provided good/bad pair in this section.

**Apply Uber in the overlap.** Use comma-ok for ordinary assertions even where this Effective Go section assumes the dynamic type is known. A one-result assertion can panic on a different dynamic type; the assertion used to re-panic in the recover example is a separate historical illustration of that mechanism.

Type switches are a form of conversion: they take an interface and, for each case in the switch, in a sense convert it to the type of that case. Here's a simplified version of how the code under `fmt.Printf` turns a value into a string using a type switch. If it's already a string, we want the actual string value held by the interface, while if it has a `String` method we want the result of calling the method.

```go
type Stringer interface {
    String() string
}

var value interface{} // Value provided by caller.
switch str := value.(type) {
case string:
    return str
case Stringer:
    return str.String()
}
```

The first case finds a concrete value; the second converts the interface into another interface.
It's perfectly fine to mix types this way.

What if there's only one type we care about? If we know the value holds a `string` and we just want to extract it? A one-case type switch would do, but so would a type assertion. A type assertion takes an interface value and extracts from it a value of the specified explicit type. The syntax borrows from the clause opening a type switch, but with an explicit type rather than the `type` keyword:

```go
value.(typeName)
```

and the result is a new value with the static type `typeName`. That type must either be the concrete type held by the interface, or a second interface type that the value can be converted to. To extract the string we know is in the value, we could write:

```go
str := value.(string)
```

But if it turns out that the value does not contain a string, the program will crash with a
run-time error. To guard against that, use the "comma, ok" idiom to test, safely, whether the
value is a string:

```go
str, ok := value.(string)
if ok {
    fmt.Printf("string value is: %q\n", str)
} else {
    fmt.Printf("value is not a string\n")
}
```

If the type assertion fails, `str` will still exist and be of type string, but it will have the zero value, an empty string.

As an illustration of the capability, here's an `if`-`else` statement that's equivalent to the type switch that opened this section.

```go
if str, ok := value.(string); ok {
    return str
} else if str, ok := value.(Stringer); ok {
    return str.String()
}
```

## Effective Go: Generality

*Source: `_content/doc/effective_go.html` lines 2118–2188.*
No source-provided good/bad pair in this section.

**Scope:** Returning a useful interface can hide concrete machinery when nothing else needs exposing. Uber's functional option constructors do this for their option values; returning a concrete connection is not a contrary rule.

If a type exists only to implement an interface and will never have exported methods beyond that
interface, there is no need to export the type itself. Exporting just the interface makes it
clear the value has no interesting behavior beyond what is described in the interface. It also
avoids the need to repeat the documentation on every instance of a common method.

In such cases, the constructor should return an interface value rather than the implementing type. As an example, in the hash libraries both `crc32.NewIEEE` and `adler32.New` return the interface type `hash.Hash32`. Substituting the CRC-32 algorithm for Adler-32 in a Go program requires only changing the constructor call; the rest of the code is unaffected by the change of algorithm.

A similar approach allows the streaming cipher algorithms in the various `crypto` packages to be separated from the block ciphers they chain together. The `Block` interface in the `crypto/cipher` package specifies the behavior of a block cipher, which provides encryption of a single block of data. Then, by analogy with the `bufio` package, cipher packages that implement this interface can be used to construct streaming ciphers, represented by the `Stream` interface, without knowing the details of the block encryption.

The `crypto/cipher` interfaces look like this:

```go
type Block interface {
    BlockSize() int
    Encrypt(dst, src []byte)
    Decrypt(dst, src []byte)
}

type Stream interface {
    XORKeyStream(dst, src []byte)
}
```

Here's the definition of the counter mode (CTR) stream, which turns a block cipher into a
streaming cipher; notice that the block cipher's details are abstracted away:

```go
// NewCTR returns a Stream that encrypts/decrypts using the given Block in
// counter mode. The length of iv must be the same as the Block's block size.
func NewCTR(block Block, iv []byte) Stream
```

`NewCTR` applies not just to one specific encryption algorithm and data source but to any implementation of the `Block` interface and any `Stream`. Because they return interface values, replacing CTR encryption with other encryption modes is a localized change. The constructor calls must be edited, but because the surrounding code must treat the result only as a `Stream`, it won't notice the difference.

## Effective Go: Interfaces and methods

*Source: `_content/doc/effective_go.html` lines 2190–2341.*
No source-provided good/bad pair in this section.

Since almost anything can have methods attached, almost anything can satisfy an interface. One illustrative example is in the `http` package, which defines the `Handler` interface. Any object that implements `Handler` can serve HTTP requests.

```go
type Handler interface {
    ServeHTTP(ResponseWriter, *Request)
}
```

`ResponseWriter` is itself an interface that provides access to the methods needed to return the response to the client. Those methods include the standard `Write` method, so an `http.ResponseWriter` can be used wherever an `io.Writer` can be used. `Request` is a struct containing a parsed representation of the request from the client.

For brevity, let's ignore POSTs and assume HTTP requests are always GETs; that simplification
does not affect the way the handlers are set up. Here's a trivial implementation of a handler to
count the number of times the page is visited.

```go
// Simple counter server.
type Counter struct {
    n int
}

func (ctr *Counter) ServeHTTP(w http.ResponseWriter, req *http.Request) {
    ctr.n++
    fmt.Fprintf(w, "counter = %d\n", ctr.n)
}
```

(Keeping with our theme, note how `Fprintf` can print to an `http.ResponseWriter`.) In a real server, access to `ctr.n` would need protection from concurrent access. See the `sync` and `atomic` packages for suggestions.

For reference, here's how to attach such a server to a node on the URL tree.

```go
import "net/http"
...
ctr := new(Counter)
http.Handle("/counter", ctr)
```

But why make `Counter` a struct? An integer is all that's needed. (The receiver needs to be a pointer so the increment is visible to the caller.)

```go
// Simpler counter server.
type Counter int

func (ctr *Counter) ServeHTTP(w http.ResponseWriter, req *http.Request) {
    *ctr++
    fmt.Fprintf(w, "counter = %d\n", *ctr)
}
```

What if your program has some internal state that needs to be notified that a page has been
visited? Tie a channel to the web page.

```go
// A channel that sends a notification on each visit.
// (Probably want the channel to be buffered.)
type Chan chan *http.Request

func (ch Chan) ServeHTTP(w http.ResponseWriter, req *http.Request) {
    ch <- req
    fmt.Fprint(w, "notification sent")
}
```

Finally, let's say we wanted to present on `/args` the arguments used when invoking the server binary. It's easy to write a function to print the arguments.

```go
func ArgServer() {
    fmt.Println(os.Args)
}
```

How do we turn that into an HTTP server? We could make `ArgServer` a method of some type whose value we ignore, but there's a cleaner way. Since we can define a method for any type except pointers and interfaces, we can write a method for a function. The `http` package contains this code:

```go
// The HandlerFunc type is an adapter to allow the use of
// ordinary functions as HTTP handlers.  If f is a function
// with the appropriate signature, HandlerFunc(f) is a
// Handler object that calls f.
type HandlerFunc func(ResponseWriter, *Request)

// ServeHTTP calls f(w, req).
func (f HandlerFunc) ServeHTTP(w ResponseWriter, req *Request) {
    f(w, req)
}
```

`HandlerFunc` is a type with a method, `ServeHTTP`, so values of that type can serve HTTP requests. Look at the implementation of the method: the receiver is a function, `f`, and the method calls `f`. That may seem odd but it's not that different from, say, the receiver being a channel and the method sending on the channel.

To make `ArgServer` into an HTTP server, we first modify it to have the right signature.

```go
// Argument server.
func ArgServer(w http.ResponseWriter, req *http.Request) {
    fmt.Fprintln(w, os.Args)
}
```

`ArgServer` now has the same signature as `HandlerFunc`, so it can be converted to that type to access its methods, just as we converted `Sequence` to `IntSlice` to access `IntSlice.Sort`. The code to set it up is concise:

```go
http.Handle("/args", http.HandlerFunc(ArgServer))
```

When someone visits the page `/args`, the handler installed at that page has value `ArgServer` and type `HandlerFunc`. The HTTP server will invoke the method `ServeHTTP` of that type, with `ArgServer` as the receiver, which will in turn call `ArgServer` (via the invocation `f(w, req)` inside `HandlerFunc.ServeHTTP`). The arguments will then be displayed.

In this section we have made an HTTP server from a struct, an integer, a channel, and a
function, all because interfaces are just sets of methods, which can be defined for (almost) any
type.

## Effective Go: Interface checks

*Source: `_content/doc/effective_go.html` lines 2461–2532.*
No source-provided good/bad pair in this section.

**Scope:** Follow [Uber's conformance triggers](#uber-verify-interface-compliance) for contractual or user-sensitive interface satisfaction. Don't blindly add assertions to every static conversion.

As we saw in the discussion of interfaces above, a type need not declare explicitly that it implements an interface. Instead, a type implements the interface just by implementing the interface's methods. In practice, most interface conversions are static and therefore checked at compile time. For example, passing an `*os.File` to a function expecting an `io.Reader` will not compile unless `*os.File` implements the `io.Reader` interface.

Some interface checks do happen at run-time, though. One instance is in the `encoding/json` package, which defines a `Marshaler` interface. When the JSON encoder receives a value that implements that interface, the encoder invokes the value's marshaling method to convert it to JSON instead of doing the standard conversion. The encoder checks this property at run time with a type assertion like:

```go
m, ok := val.(json.Marshaler)
```

If it's necessary only to ask whether a type implements an interface, without actually using the
interface itself, perhaps as part of an error check, use the blank identifier to ignore the
type-asserted value:

```go
if _, ok := val.(json.Marshaler); ok {
    fmt.Printf("value %v of type %T implements json.Marshaler\n", val, val)
}
```

One place this situation arises is when it is necessary to guarantee within the package implementing the type that it actually satisfies the interface. If a type—for example, `json.RawMessage`—needs a custom JSON representation, it should implement `json.Marshaler`, but there are no static conversions that would cause the compiler to verify this automatically. If the type inadvertently fails to satisfy the interface, the JSON encoder will still work, but will not use the custom implementation. To guarantee that the implementation is correct, a global declaration using the blank identifier can be used in the package:

```go
var _ json.Marshaler = (*RawMessage)(nil)
```

In this declaration, the assignment involving a conversion of a `*RawMessage` to a `Marshaler` requires that `*RawMessage` implements `Marshaler`, and that property will be checked at compile time. Should the `json.Marshaler` interface change, this package will no longer compile and we will be on notice that it needs to be updated.

The appearance of the blank identifier in this construct indicates that the declaration exists
only for the type checking, not to create a variable. Don't do this for every type that
satisfies an interface, though. By convention, such declarations are only used when there are no
static conversions already present in the code, which is a rare event.

## Effective Go: Embedding

*Source: `_content/doc/effective_go.html` lines 2535–2704.*
No source-provided good/bad pair in this section.

**Context before copying:** Follow [Uber's public embedding rule](#uber-avoid-embedding-types-in-public-structs) where the original `Job`/`ReadWriter` struct examples favor convenience. The interface-in-interface composition and language mechanics below remain valid. Use Uber's keyed struct-literal default instead of the positional `Job` literal. Effective Go supplies no original Good/Bad counterpart for `Job`.

Go does not provide the typical, type-driven notion of subclassing, but it does have the ability
to “borrow” pieces of an implementation by embedding types within a struct or interface.

Interface embedding is very simple. We've mentioned the `io.Reader` and `io.Writer` interfaces before; here are their definitions.

```go
type Reader interface {
    Read(p []byte) (n int, err error)
}

type Writer interface {
    Write(p []byte) (n int, err error)
}
```

The `io` package also exports several other interfaces that specify objects that can implement several such methods. For instance, there is `io.ReadWriter`, an interface containing both `Read` and `Write`. We could specify `io.ReadWriter` by listing the two methods explicitly, but it's easier and more evocative to embed the two interfaces to form the new one, like this:

```go
// ReadWriter is the interface that combines the Reader and Writer interfaces.
type ReadWriter interface {
    Reader
    Writer
}
```

This says just what it looks like: A `ReadWriter` can do what a `Reader` does and what a `Writer` does; it is a union of the embedded interfaces. Only interfaces can be embedded within interfaces.

The same basic idea applies to structs, but with more far-reaching implications. The `bufio` package has two struct types, `bufio.Reader` and `bufio.Writer`, each of which of course implements the analogous interfaces from package `io`. And `bufio` also implements a buffered reader/writer, which it does by combining a reader and a writer into one struct using embedding: it lists the types within the struct but does not give them field names.

```go
// ReadWriter stores pointers to a Reader and a Writer.
// It implements io.ReadWriter.
type ReadWriter struct {
    *Reader  // *bufio.Reader
    *Writer  // *bufio.Writer
}
```

The embedded elements are pointers to structs and of course must be initialized to point to valid structs before they can be used. The `ReadWriter` struct could be written as

```go
type ReadWriter struct {
    reader *Reader
    writer *Writer
}
```

but then to promote the methods of the fields and to satisfy the `io` interfaces, we would also need to provide forwarding methods, like this:

```go
func (rw *ReadWriter) Read(p []byte) (n int, err error) {
    return rw.reader.Read(p)
}
```

By embedding the structs directly, we avoid this bookkeeping. The methods of embedded types come along for free, which means that `bufio.ReadWriter` not only has the methods of `bufio.Reader` and `bufio.Writer`, it also satisfies all three interfaces: `io.Reader`, `io.Writer`, and `io.ReadWriter`.

There's an important way in which embedding differs from subclassing. When we embed a type, the methods of that type become methods of the outer type, but when they are invoked the receiver of the method is the inner type, not the outer one. In our example, when the `Read` method of a `bufio.ReadWriter` is invoked, it has exactly the same effect as the forwarding method written out above; the receiver is the `reader` field of the `ReadWriter`, not the `ReadWriter` itself.

Embedding can also be a simple convenience. This example shows an embedded field alongside a
regular, named field.

```go
type Job struct {
    Command string
    *log.Logger
}
```

The `Job` type now has the `Print`, `Printf`, `Println` and other methods of `*log.Logger`. We could have given the `Logger` a field name, of course, but it's not necessary to do so. And now, once initialized, we can log to the `Job`:

```go
job.Println("starting now...")
```

The `Logger` is a regular field of the `Job` struct, so we can initialize it in the usual way inside the constructor for `Job`, like this,

```go
func NewJob(command string, logger *log.Logger) *Job {
    return &Job{command, logger}
}
```

or with a composite literal,

```go
job := &Job{command, log.New(os.Stderr, "Job: ", log.Ldate)}
```

If we need to refer to an embedded field directly, the type name of the field, ignoring the package qualifier, serves as a field name, as it did in the `Read` method of our `ReadWriter` struct. Here, if we needed to access the `*log.Logger` of a `Job` variable `job`, we would write `job.Logger`, which would be useful if we wanted to refine the methods of `Logger`.

```go
func (job *Job) Printf(format string, args ...interface{}) {
    job.Logger.Printf("%q: %s", job.Command, fmt.Sprintf(format, args...))
}
```

Embedding types introduces the problem of name conflicts but the rules to resolve them are simple. First, a field or method `X` hides any other item `X` in a more deeply nested part of the type. If `log.Logger` contained a field or method called `Command`, the `Command` field of `Job` would dominate it.

Second, if the same name appears at the same nesting level, it is usually an error; it would be erroneous to embed `log.Logger` if the `Job` struct contained another field or method called `Logger`. However, if the duplicate name is never mentioned in the program outside the type definition, it is OK. This qualification provides some protection against changes made to types embedded from outside; there is no problem if a field is added that conflicts with another field in another subtype if neither field is ever used.

## Source headings and adaptation scope

- **Initializing Structs**: heading in the rendered Uber guide; its content is indexed above.

See the [source and mapping indexes](../provenance/sources.md) and [attribution and licenses](../licenses/NOTICE.md).
