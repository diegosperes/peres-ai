# Concurrency and performance

**Adapted from Effective Go and the Uber Go Style Guide.** Reorganized by topic with combined guidance and historical notes; publisher navigation was removed or localized. Example code and authored labels are preserved.

[Skill entry](../SKILL.md) · [Offline provenance](../provenance/sources.md) · [Attribution](../licenses/NOTICE.md)

## Apply the guidance

- Prefer communication for transferring ownership; the promise of avoiding races depends on exclusive use of the data. A mutex may be clearer for shared state such as a reference count. For atomic state, use the same atomic discipline for every access.
- Start goroutines only when they can finish predictably or be told to stop, and in either case provide a way to wait. For one worker a done channel suffices; for several use a wait group. Make lifecycle ownership explicit and avoid starting workers in `init`.
- Prefer unbuffered channels or capacity one; bigger buffers need a defensible size and a plan for saturation. A bounded semaphore or a free list with intentionally defined full/empty behavior has a concrete purpose. Bounding in-flight work does not by itself bound the number of goroutines.
- Use capacity hints when size is foreseeable, understanding that a map hint is not a capacity guarantee. For hot paths use `strconv` for primitive conversions and hoist repeated conversions of invariant strings to byte slices. This does not replace general aggregate formatting with `fmt`.
- Design concurrency separately from CPU parallelism. Join independent work before consuming its aggregate result. Account for Go 1.22 loop declarations and do not treat Effective Go's old runtime defaults as current guarantees.

## Source sections

Use the headings for the adapted source explanations and original examples. Locations are for direct local file reads.

- [Uber: Channel Size is One or None](#uber-channel-size-is-one-or-none) — line 38
- [Uber: Use `go.uber.org/atomic`](#uber-use-gouberorgatomic) — line 68
- [Uber: Don't fire-and-forget goroutines](#uber-dont-fire-and-forget-goroutines) — line 123
- [Uber: Wait for goroutines to exit](#uber-wait-for-goroutines-to-exit) — line 198
- [Uber: No goroutines in `init()`](#uber-no-goroutines-in-init) — line 239
- [Uber: Performance](#uber-performance) — line 311
- [Uber: Prefer strconv over fmt](#uber-prefer-strconv-over-fmt) — line 318
- [Uber: Avoid repeated string-to-byte conversions](#uber-avoid-repeated-string-to-byte-conversions) — line 355
- [Uber: Prefer Specifying Container Capacity](#uber-prefer-specifying-container-capacity) — line 393
- [Uber: Specifying Map Capacity Hints](#uber-specifying-map-capacity-hints) — line 402
- [Uber: Specifying Slice Capacity](#uber-specifying-slice-capacity) — line 453
- [Effective Go: Concurrency](#effective-go-concurrency) — line 506
- [Effective Go: Share by communicating](#effective-go-share-by-communicating) — line 511
- [Effective Go: Goroutines](#effective-go-goroutines) — line 538
- [Effective Go: Channels](#effective-go-channels) — line 578
- [Effective Go: Channels of channels](#effective-go-channels-of-channels) — line 672
- [Effective Go: Parallelization](#effective-go-parallelization) — line 722
- [Effective Go: A leaky buffer](#effective-go-a-leaky-buffer) — line 786

## Uber: Channel Size is One or None

*Source: `src/channel-size.md` lines 1–26; rendered as `style.md` lines 522–547.*

**Scope:** Effective Go's larger semaphore and buffer-pool capacities are illustrative cases with a concrete purpose. They don't reverse Uber's sizing default: explain why the chosen bound is correct and what overload does.

Channels should usually have a size of one or be unbuffered. By default,
channels are unbuffered and have a size of zero. Any other size
must be subject to a high level of scrutiny. Consider how the size is
determined, what prevents the channel from filling up under load and blocking
writers, and what happens when this occurs.

**Bad** / **Good**

**Bad**

```go
// Ought to be enough for anybody!
c := make(chan int, 64)
```

**Good**

```go
// Size of one
c := make(chan int, 1) // or
// Unbuffered channel, size of zero
c := make(chan int)
```

## Uber: Use `go.uber.org/atomic`

*Source: `src/atomic.md` lines 1–54; rendered as `style.md` lines 1247–1297.*

**Scope:** The source recommends a typed wrapper to prevent mixing plain and atomic access. The underlying rule is to make every access atomic or otherwise properly synchronized; this is not a ban on mutexes.

Atomic operations with the `sync/atomic` package operate on the raw types
(`int32`, `int64`, etc.) so it is easy to forget to use the atomic operation to
read or modify the variables.

`go.uber.org/atomic` adds type safety to these operations by hiding the
underlying type. Additionally, it includes a convenient `atomic.Bool` type.

**Bad** / **Good**

**Bad**

```go
type foo struct {
  running int32  // atomic
}

func (f *foo) start() {
  if atomic.SwapInt32(&f.running, 1) == 1 {
     // already running…
     return
  }
  // start the Foo
}

func (f *foo) isRunning() bool {
  return f.running == 1  // race!
}
```

**Good**

```go
type foo struct {
  running atomic.Bool
}

func (f *foo) start() {
  if f.running.Swap(true) {
     // already running…
     return
  }
  // start the Foo
}

func (f *foo) isRunning() bool {
  return f.running.Load()
}
```

## Uber: Don't fire-and-forget goroutines

*Source: `src/goroutine-forget.md` lines 1–76; rendered as `style.md` lines 1956–2031.*

**Two separate steps:** If the worker will not exit predictably, signal that it should stop. The Good example uses `close(stop)` to request shutdown, then waits for exit by receiving from `done`. Signaling is not waiting. Even a worker that finishes on its own needs a way to [wait for completion](#uber-wait-for-goroutines-to-exit).

Goroutines are lightweight, but they're not free:
at minimum, they cost memory for their stack and CPU to be scheduled.
While these costs are small for typical uses of goroutines,
they can cause significant performance issues
when spawned in large numbers without controlled lifetimes.
Goroutines with unmanaged lifetimes can also cause other issues
like preventing unused objects from being garbage collected
and holding onto resources that are otherwise no longer used.

Therefore, do not leak goroutines in production code.
Use `go.uber.org/goleak`
to test for goroutine leaks inside packages that may spawn goroutines.

In general, every goroutine:

- must have a predictable time at which it will stop running; or
- there must be a way to signal to the goroutine that it should stop

In both cases, there must be a way for code to block and wait for the goroutine to
finish.

For example:

**Bad** / **Good**

**Bad**

```go
go func() {
  for {
    flush()
    time.Sleep(delay)
  }
}()
```

**Good**

```go
var (
  stop = make(chan struct{}) // tells the goroutine to stop
  done = make(chan struct{}) // tells us that the goroutine exited
)
go func() {
  defer close(done)

  ticker := time.NewTicker(delay)
  defer ticker.Stop()
  for {
    select {
    case <-ticker.C:
      flush()
    case <-stop:
      return
    }
  }
}()

// Elsewhere...
close(stop)  // signal the goroutine to stop
<-done       // and wait for it to exit
```

There's no way to stop this goroutine.
This will run until the application exits.

This goroutine can be stopped with `close(stop)`,
and we can wait for it to exit with `<-done`.

## Uber: Wait for goroutines to exit

*Source: `src/goroutine-exit.md` lines 1–32; rendered as `style.md` lines 2036–2067.*
No source-provided good/bad pair in this section.

**Wait in both cases:** Whether the worker stops on its own or needs a [separate stop request](#uber-dont-fire-and-forget-goroutines), provide a way to wait for it to finish. The examples in this section show the wait, not the stop request.

Given a goroutine spawned by the system,
there must be a way to wait for the goroutine to exit.
There are two popular ways to do this:

- Use a `sync.WaitGroup` to wait for multiple goroutines to complete.
  Do this if there are multiple goroutines that you want to wait for.

```go
var wg sync.WaitGroup
for i := 0; i < N; i++ {
  wg.Go(...)
}

// To wait for all to finish:
wg.Wait()
```

- Add another `chan struct{}` that the goroutine closes when it's done.
  Do this if there's only one goroutine.

**Single worker: wait only.** The worker closes `done` on exit; `<-done` waits for completion and does not signal the worker to stop.
If the worker does not finish predictably, [signal stop separately, then wait](#uber-dont-fire-and-forget-goroutines).

```go
done := make(chan struct{})
go func() {
  defer close(done)
  // ...
}()

// To wait for the goroutine to finish:
<-done
```

## Uber: No goroutines in `init()`

*Source: `src/goroutine-init.md` lines 1–75; rendered as `style.md` lines 2069–2143.*

`init()` functions should not spawn goroutines.
See also [Avoid init()](types-data.md#uber-avoid-init).

If a package has need of a background goroutine,
it must expose an object that is responsible for managing a goroutine's
lifetime.
The object must provide a method (`Close`, `Stop`, `Shutdown`, etc)
that signals the background goroutine to stop, and waits for it to exit.

**Bad** / **Good**

**Bad**

```go
func init() {
  go doWork()
}

func doWork() {
  for {
    // ...
  }
}
```

**Good**

```go
type Worker struct{ /* ... */ }

func NewWorker(...) *Worker {
  w := &Worker{
    stop: make(chan struct{}),
    done: make(chan struct{}),
    // ...
  }
  go w.doWork()
  return w
}

func (w *Worker) doWork() {
  defer close(w.done)
  for {
    // ...
    case <-w.stop:
      return
  }
}

// Shutdown tells the worker to stop
// and waits until it has finished.
func (w *Worker) Shutdown() {
  close(w.stop)
  <-w.done
}
```

Spawns a background goroutine unconditionally when the user exports this package.
The user has no control over the goroutine or a means of stopping it.

Spawns the worker only if the user requests it.
Provides a means of shutting down the worker so that the user can free up
resources used by the worker.

Note that you should use `WaitGroup`s if the worker manages multiple
goroutines.
See [Wait for goroutines to exit](concurrency-performance.md#uber-wait-for-goroutines-to-exit).

## Uber: Performance

*Source: `src/performance.md` lines 1–3; rendered as `style.md` lines 2148–2150.*
No source-provided good/bad pair in this section.

Performance-specific guidelines apply only to the hot path.

## Uber: Prefer strconv over fmt

*Source: `src/strconv.md` lines 1–36; rendered as `style.md` lines 2152–2187.*

When converting primitives to/from strings, `strconv` is faster than
`fmt`.

**Bad** / **Good**

**Bad**

```go
for i := 0; i < b.N; i++ {
  s := fmt.Sprint(rand.Int())
}
```

**Good**

```go
for i := 0; i < b.N; i++ {
  s := strconv.Itoa(rand.Int())
}
```

**Bad**

```plain
BenchmarkFmtSprint-4    143 ns/op    2 allocs/op
```

**Good**

```plain
BenchmarkStrconv-4    64.2 ns/op    1 allocs/op
```

## Uber: Avoid repeated string-to-byte conversions

*Source: `src/string-byte-slice.md` lines 1–37; rendered as `style.md` lines 2192–2228.*

Do not create byte slices from a fixed string repeatedly. Instead, perform the
conversion once and capture the result.

**Bad** / **Good**

**Bad**

```go
for i := 0; i < b.N; i++ {
  w.Write([]byte("Hello world"))
}
```

**Good**

```go
data := []byte("Hello world")
for i := 0; i < b.N; i++ {
  w.Write(data)
}
```

**Bad**

```plain
BenchmarkBad-4   50000000   22.2 ns/op
```

**Good**

```plain
BenchmarkGood-4  500000000   3.25 ns/op
```

## Uber: Prefer Specifying Container Capacity

*Source: `src/container-capacity.md` lines 1–5; rendered as `style.md` lines 2233–2237.*
No source-provided good/bad pair in this section.

Specify container capacity where possible in order to allocate memory for the
container up front. This minimizes subsequent allocations (by copying and
resizing of the container) as elements are added.

## Uber: Specifying Map Capacity Hints

*Source: `src/container-capacity.md` lines 7–60; rendered as `style.md` lines 2239–2292.*

Where possible, provide capacity hints when initializing
maps with `make()`.

```go
make(map[T1]T2, hint)
```

Providing a capacity hint to `make()` tries to right-size the
map at initialization time, which reduces the need for growing
the map and allocations as elements are added to the map.

Note that, unlike slices, map capacity hints do not guarantee complete,
preemptive allocation, but are used to approximate the number of hashmap buckets
required. Consequently, allocations may still occur when adding elements to the
map, even up to the specified capacity.

**Bad** / **Good**

**Bad**

```go
files, _ := os.ReadDir("./files")

m := make(map[string]os.DirEntry)
for _, f := range files {
    m[f.Name()] = f
}
```

**Good**

```go

files, _ := os.ReadDir("./files")

m := make(map[string]os.DirEntry, len(files))
for _, f := range files {
    m[f.Name()] = f
}
```

`m` is created without a size hint; the map will resize
dynamically, causing multiple allocations as it grows.

`m` is created with a size hint; there may be fewer
allocations at assignment time.

## Uber: Specifying Slice Capacity

*Source: `src/container-capacity.md` lines 65–116; rendered as `style.md` lines 2297–2348.*

Where possible, provide capacity hints when initializing slices with `make()`,
particularly when appending.

```go
make([]T, length, capacity)
```

Unlike maps, slice capacity is not a hint: the compiler will allocate enough
memory for the capacity of the slice as provided to `make()`, which means that
subsequent `append()` operations will incur zero allocations (until the length
of the slice matches the capacity, after which any appends will require a resize
to hold additional elements).

**Bad** / **Good**

**Bad**

```go
for n := 0; n < b.N; n++ {
  data := make([]int, 0)
  for k := 0; k < size; k++{
    data = append(data, k)
  }
}
```

**Good**

```go
for n := 0; n < b.N; n++ {
  data := make([]int, 0, size)
  for k := 0; k < size; k++{
    data = append(data, k)
  }
}
```

**Bad**

```plain
BenchmarkBad-4    100000000    2.48s
```

**Good**

```plain
BenchmarkGood-4   100000000    0.21s
```

## Effective Go: Concurrency

*Source: `_content/doc/effective_go.html` lines 2707–2707.*
No source-provided good/bad pair in this section.

## Effective Go: Share by communicating

*Source: `_content/doc/effective_go.html` lines 2709–2743.*
No source-provided good/bad pair in this section.

Concurrent programming is a large topic and there is space only for some Go-specific highlights
here.

Concurrent programming in many environments is made difficult by the subtleties required to
implement correct access to shared variables. Go encourages a different approach in which shared
values are passed around on channels and, in fact, never actively shared by separate threads of
execution. Only one goroutine has access to the value at any given time. Data races cannot
occur, by design. To encourage this way of thinking we have reduced it to a slogan:

> Do not communicate by sharing memory; instead, share memory by communicating.

This approach can be taken too far. Reference counts may be best done by putting a mutex around
an integer variable, for instance. But as a high-level approach, using channels to control
access makes it easier to write clear, correct programs.

One way to think about this model is to consider a typical single-threaded program running on
one CPU. It has no need for synchronization primitives. Now run another such instance; it too
needs no synchronization. Now let those two communicate; if the communication is the
synchronizer, there's still no need for other synchronization. Unix pipelines, for example, fit
this model perfectly. Although Go's approach to concurrency originates in Hoare's Communicating
Sequential Processes (CSP), it can also be seen as a type-safe generalization of Unix pipes.

## Effective Go: Goroutines

*Source: `_content/doc/effective_go.html` lines 2745–2792.*
No source-provided good/bad pair in this section.

**Scope:** A background demonstration is not a production lifetime design. Even naturally terminating workers need a way to join; see [Uber's waiting guidance](#uber-wait-for-goroutines-to-exit).

They're called goroutines because the existing terms—threads, coroutines, processes, and so
on—convey inaccurate connotations. A goroutine has a simple model: it is a function executing
concurrently with other goroutines in the same address space. It is lightweight, costing little
more than the allocation of stack space. And the stacks start small, so they are cheap, and grow
by allocating (and freeing) heap storage as required.

Goroutines are multiplexed onto multiple OS threads so if one should block, such as while
waiting for I/O, others continue to run. Their design hides many of the complexities of thread
creation and management.

Prefix a function or method call with the `go` keyword to run the call in a new goroutine. When the call completes, the goroutine exits, silently. (The effect is similar to the Unix shell's `&` notation for running a command in the background.)

```go
go list.Sort()  // run list.Sort concurrently; don't wait for it.
```

A function literal can be handy in a goroutine invocation.

```go
func Announce(message string, delay time.Duration) {
    go func() {
        time.Sleep(delay)
        fmt.Println(message)
    }()  // Note the parentheses - must call the function.
}
```

In Go, function literals are closures: the implementation makes sure the variables referred to
by the function survive as long as they are active.

These examples aren't too practical because the functions have no way of signaling completion.
For that, we need channels.

## Effective Go: Channels

*Source: `_content/doc/effective_go.html` lines 2794–2919.*
No source-provided good/bad pair in this section.

**Scope:** The worker-pool sketch's quit channel exits `Serve`; that alone doesn't stop or join the workers. Keep Uber's explicit lifecycle contract. Go 1.22 gives newly declared range variables per-iteration identity under the new language semantics; assigning to pre-existing range variables does not.

Like maps, channels are allocated with `make`, and the resulting value acts as a reference to an underlying data structure. If an optional integer parameter is provided, it sets the buffer size for the channel. The default is zero, for an unbuffered or synchronous channel.

```go
ci := make(chan int)            // unbuffered channel of integers
cj := make(chan int, 0)         // unbuffered channel of integers
cs := make(chan *os.File, 100)  // buffered channel of pointers to Files
```

Unbuffered channels combine communication—the exchange of a value—with
synchronization—guaranteeing that two calculations (goroutines) are in a known state.

There are lots of nice idioms using channels. Here's one to get us started. In the previous
section we launched a sort in the background. A channel can allow the launching goroutine to
wait for the sort to complete.

```go
c := make(chan int)  // Allocate a channel.
// Start the sort in a goroutine; when it completes, signal on the channel.
go func() {
    list.Sort()
    c <- 1  // Send a signal; value does not matter.
}()
doSomethingForAWhile()
<-c   // Wait for sort to finish; discard sent value.
```

Receivers always block until there is data to receive. If the channel is unbuffered, the sender
blocks until the receiver has received the value. If the channel has a buffer, the sender blocks
only until the value has been copied to the buffer; if the buffer is full, this means waiting
until some receiver has retrieved a value.

A buffered channel can be used like a semaphore, for instance to limit throughput. In this example, incoming requests are passed to `handle`, which sends a value into the channel, processes the request, and then receives a value from the channel to ready the “semaphore” for the next consumer. The capacity of the channel buffer limits the number of simultaneous calls to `process`.

```go
var sem = make(chan int, MaxOutstanding)

func handle(r *Request) {
    sem <- 1    // Wait for active queue to drain.
    process(r)  // May take a long time.
    <-sem       // Done; enable next request to run.
}

func Serve(queue chan *Request) {
    for {
        req := <-queue
        go handle(req)  // Don't wait for handle to finish.
    }
}
```

Once `MaxOutstanding` handlers are executing `process`, any more will block trying to send into the filled channel buffer, until one of the existing handlers finishes and receives from the buffer.

This design has a problem, though: `Serve` creates a new goroutine for every incoming request, even though only `MaxOutstanding` of them can run at any moment. As a result, the program can consume unlimited resources if the requests come in too fast. We can address that deficiency by changing `Serve` to gate the creation of the goroutines:

```go
func Serve(queue chan *Request) {
    for req := range queue {
        sem <- 1
        go func() {
            process(req)
            <-sem
        }()
    }
}
```

In Go versions before 1.22 this code has a bug: its range variable is shared across the
goroutines. See the version distinction above.

Another approach that manages resources well is to start a fixed number of `handle` goroutines all reading from the request channel. The number of goroutines limits the number of simultaneous calls to `process`. This `Serve` function also accepts a channel on which it will be told to exit; after launching the goroutines it blocks receiving from that channel.

```go
func handle(queue chan *Request) {
    for r := range queue {
        process(r)
    }
}

func Serve(clientRequests chan *Request, quit chan bool) {
    // Start handlers
    for i := 0; i < MaxOutstanding; i++ {
        go handle(clientRequests)
    }
    <-quit  // Wait to be told to exit.
}
```

## Effective Go: Channels of channels

*Source: `_content/doc/effective_go.html` lines 2921–2974.*
No source-provided good/bad pair in this section.

One of the most important properties of Go is that a channel is a first-class value that can be
allocated and passed around like any other. A common use of this property is to implement safe,
parallel demultiplexing.

In the example in the previous section, `handle` was an idealized handler for a request but we didn't define the type it was handling. If that type includes a channel on which to reply, each client can provide its own path for the answer. Here's a schematic definition of type `Request`.

```go
type Request struct {
    args        []int
    f           func([]int) int
    resultChan  chan int
}
```

The client provides a function and its arguments, as well as a channel inside the request object
on which to receive the answer.

```go
func sum(a []int) (s int) {
    for _, v := range a {
        s += v
    }
    return
}

request := &Request{[]int{3, 4, 5}, sum, make(chan int)}
// Send request
clientRequests <- request
// Wait for response.
fmt.Printf("answer: %d\n", <-request.resultChan)
```

On the server side, the handler function is the only thing that changes.

```go
func handle(queue chan *Request) {
    for req := range queue {
        req.resultChan <- req.f(req.args)
    }
}
```

There's clearly a lot more to do to make it realistic, but this code is a framework for a
rate-limited, parallel, non-blocking RPC system, and there's not a mutex in sight.

## Effective Go: Parallelization

*Source: `_content/doc/effective_go.html` lines 2976–3054.*
No source-provided good/bad pair in this section.

**Historical context:** The source's `runtime.NumCPU` wording describes CPUs as cores; the API counts logical CPUs usable by the process at startup. Effective Go's equality of the default `GOMAXPROCS` and `NumCPU` is not a current guarantee; preserve its resource-limit distinction and query semantics rather than hard-coding the old default.

Another application of these ideas is to parallelize a calculation across multiple CPU cores. If
the calculation can be broken into separate pieces that can execute independently, it can be
parallelized, with a channel to signal when each piece completes.

Let's say we have an expensive operation to perform on a vector of items, and that the value of
the operation on each item is independent, as in this idealized example.

```go
type Vector []float64

// Apply the operation to v[i], v[i+1] ... up to v[n-1].
func (v Vector) DoSome(i, n int, u Vector, c chan int) {
    for ; i < n; i++ {
        v[i] += u.Op(v[i])
    }
    c <- 1    // signal that this piece is done
}
```

We launch the pieces independently in a loop, one per CPU. They can complete in any order but it
doesn't matter; we just count the completion signals by draining the channel after launching all
the goroutines.

```go
const numCPU = 4 // number of CPU cores

func (v Vector) DoAll(u Vector) {
    c := make(chan int, numCPU)  // Buffering optional but sensible.
    for i := 0; i < numCPU; i++ {
        go v.DoSome(i*len(v)/numCPU, (i+1)*len(v)/numCPU, u, c)
    }
    // Drain the channel.
    for i := 0; i < numCPU; i++ {
        <-c    // wait for one task to complete
    }
    // All done.
}
```

Rather than create a constant value for numCPU, we can ask the runtime what value is appropriate. The function `runtime.NumCPU` returns the number of hardware CPU cores in the machine, so we could write

```go
var numCPU = runtime.NumCPU()
```

There is also a function `runtime.GOMAXPROCS`, which reports (or sets) the user-specified number of cores that a Go program can have running simultaneously. It defaults to the value of `runtime.NumCPU` but can be overridden by setting the similarly named shell environment variable or by calling the function with a positive number. Calling it with zero just queries the value. Therefore if we want to honor the user's resource request, we should write

```go
var numCPU = runtime.GOMAXPROCS(0)
```

Be sure not to confuse the ideas of concurrency—structuring a program as independently executing
components—and parallelism—executing calculations in parallel for efficiency on multiple CPUs.
Although the concurrency features of Go can make some problems easy to structure as parallel
computations, Go is a concurrent language, not a parallel one, and not all parallelization
problems fit Go's model.

## Effective Go: A leaky buffer

*Source: `_content/doc/effective_go.html` lines 3055–3119.*
No source-provided good/bad pair in this section.

The tools of concurrent programming can even make non-concurrent ideas easier to express. Here's an example abstracted from an RPC package. The client goroutine loops receiving data from some source, perhaps a network. To avoid allocating and freeing buffers, it keeps a free list, and uses a buffered channel to represent it. If the channel is empty, a new buffer gets allocated. Once the message buffer is ready, it's sent to the server on `serverChan`.

```go
var freeList = make(chan *Buffer, 100)
var serverChan = make(chan *Buffer)

func client() {
    for {
        var b *Buffer
        // Grab a buffer if available; allocate if not.
        select {
        case b = <-freeList:
            // Got one; nothing more to do.
        default:
            // None free, so allocate a new one.
            b = new(Buffer)
        }
        load(b)              // Read next message from the net.
        serverChan <- b      // Send to server.
    }
}
```

The server loop receives each message from the client, processes it, and returns the buffer to
the free list.

```go
func server() {
    for {
        b := <-serverChan    // Wait for work.
        process(b)
        // Reuse buffer if there's room.
        select {
        case freeList <- b:
            // Buffer on free list; nothing more to do.
        default:
            // Free list full, just carry on.
        }
    }
}
```

The client attempts to retrieve a buffer from `freeList`; if none is available, it allocates a fresh one. The server's send to `freeList` puts `b` back on the free list unless the list is full, in which case the buffer is dropped on the floor to be reclaimed by the garbage collector. (The `default` clauses in the `select` statements execute when no other case is ready, meaning that the `selects` never block.) This implementation builds a leaky bucket free list in just a few lines, relying on the buffered channel and the garbage collector for bookkeeping.

## Source headings and adaptation scope


See the [source and mapping indexes](../provenance/sources.md) and [attribution and licenses](../licenses/NOTICE.md).
