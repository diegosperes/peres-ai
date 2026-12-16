# Source comparisons

The decisions below identify the overlap or distinction; a preserved source example is not automatically the recommended implementation. See the [coverage index](coverage.tsv) for pinned path, line, fragment digest and destination.

## R01 — Genuine conflict

**Effective Go:** embedding:2579–2627,2638–2673. **Uber:** src/embed-public.md:1–10,60–77,120–132; src/struct-embed.md:32–58.

Uber: named fields and deliberate forwarding over embedding for convenience or API leakage; preserve EG method/field promotion and interface-in-interface composition (2543–2577); retain original Job and ReadWriter examples.

Local source sections: [embedding](../references/types-data.md#effective-go-embedding); [avoid embedding types in public structs](../references/types-data.md#uber-avoid-embedding-types-in-public-structs); [embedding in structs](../references/types-data.md#uber-embedding-in-structs).

## R02 — Scope difference

**Effective Go:** blank_implements:2499–2531. **Uber:** src/interface-compliance.md:3–9,33–56.

Same blank assignment, different triggers. EG discourages extra check if a static conversion already exists; apply Uber where conformance is contractual, part of a family, or breakage affects users.

Local source sections: [interface checks](../references/types-data.md#effective-go-interface-checks); [verify interface compliance](../references/types-data.md#uber-verify-interface-compliance).

## R03 — Genuine conflict

**Effective Go:** interface_conversions:2062–2102; recover:3358–3384. **Uber:** src/type-assert.md:3–24.

Uber calls for comma-ok even where EG uses/presents one-result assertion; retain panic mechanics and intentional re-panic as authored. Hidden Uber TODO is not a user-facing exception.

Local source sections: [interface conversions and type assertions](../references/types-data.md#effective-go-interface-conversions-and-type-assertions); [recover](../references/functions-errors.md#effective-go-recover); [handle type assertion failures](../references/types-data.md#uber-handle-type-assertion-failures).

## R04 — Genuine conflict

**Effective Go:** recover:3334–3416. **Uber:** src/panic.md:3–5,14–43,49–83.

Uber return errors for ordinary parser failures; preserve irrecoverable/startup exception, tests use fatal methods, and EG internal-only panic boundary/failed assertion analysis as historical source practice.

Local source sections: [recover](../references/functions-errors.md#effective-go-recover); [dont panic](../references/functions-errors.md#uber-dont-panic).

## R05 — Genuine conflict

**Effective Go:** init:1830–1872. **Uber:** src/init.md:3–20,108–114; src/exit-main.md:3–10,67–76; src/global-mut.md:3–4.

Uber deterministic/no-I/O init default and fatal exit only in main; ordinary environment validation justifies explicit error-returning lifecycle code. Keep EG initialization order and Uber exceptions for awkward/complex initialization, pluggable registries/hooks, and deterministic precomputation.

Local source sections: [the init function](../references/types-data.md#effective-go-the-init-function); [avoid mutable globals](../references/types-data.md#uber-avoid-mutable-globals); [avoid init](../references/types-data.md#uber-avoid-init); [exit in main](../references/functions-errors.md#uber-exit-in-main).

## R06 — Genuine conflict

**Effective Go:** if:405–415; maps:1471–1480. **Uber:** src/error-once.md:18–21,30–81.

The log-and-return Chmod excerpt departs from Uber's ordinary default; keep the snippet unchanged in its if-initializer context. Log-and-degrade or match-and-degrade is different; nothing here changes the early-return rule.

Local source sections: [if](../references/functions-errors.md#effective-go-if); [maps](../references/types-data.md#effective-go-maps); [handle errors once](../references/functions-errors.md#uber-handle-errors-once).

## R07 — Genuine conflict

**Effective Go:** allocation_new:1016–1049; composite_literals:1115–1117. **Uber:** src/struct-pointer.md:3–4,11–25; src/struct-zero.md:3–19.

Uber chooses &T{} over new(T) for struct references, var for zero struct values; EG semantic equivalence and its new(expression) historical note stay distinct.

Local source sections: [allocation with new](../references/types-data.md#effective-go-allocation-with-new); [constructors and composite literals](../references/types-data.md#effective-go-constructors-and-composite-literals); [use var for zero value structs](../references/types-data.md#uber-use-var-for-zero-value-structs); [initializing struct references](../references/types-data.md#uber-initializing-struct-references).

## R08 — Genuine conflict

**Effective Go:** maps:1416–1424; variables:1834–1840. **Uber:** src/global-name.md:3–8,15–49; src/error-name.md:3–25.

Uber leading underscore for unexported top-level variables/constants; EG examples omit it. Preserve exceptions, including named error convention separately; related MixedCaps rule governs word separators.

Local source sections: [error naming](../references/functions-errors.md#uber-error-naming); [prefix unexported globals with _](../references/style.md#uber-prefix-unexported-globals-with-_).

## R09 — Genuine conflict

**Effective Go:** recover:3352–3356,3387–3398; conversions:1979–1980. **Uber:** src/builtin-name.md:3–9,46–85.

Uber discourages reusing built-in names including method-selector reuse; EG explicitly accepts local bound method error and includes copy shadow in eff_sequence.go:31–35. Preserve scopes of shadowing and authored text.

Local source sections: [recover](../references/functions-errors.md#effective-go-recover); [avoid using built in names](../references/style.md#uber-avoid-using-built-in-names).

## R10 — Genuine conflict

**Effective Go:** composite_literals:1060–1117; embedding:2663–2673. **Uber:** src/struct-field-key.md:3–4,30–41; src/struct-field-zero.md:3–5,33–48.

Uber keyed struct literals with three-or-fewer-fields test-table exception; keep zeros that convey meaning. EG final NewFile agrees; preserve earlier positional teaching stages and Job excerpt as-is.

Local source sections: [constructors and composite literals](../references/types-data.md#effective-go-constructors-and-composite-literals); [embedding](../references/types-data.md#effective-go-embedding); [use field names to initialize structs](../references/types-data.md#uber-use-field-names-to-initialize-structs); [omit zero value fields in structs](../references/types-data.md#uber-omit-zero-value-fields-in-structs).

## R11 — Scope difference

**Effective Go:** allocation_make:1135–1150; append:1288–1317. **Uber:** src/slice-nil.md:3–6,30–31,55–56,93–95.

EG generic make wording does not forbid a nil slice; EG's own Append teaches nil len/cap; Uber explicit nil-slice default and distinct JSON serialization.

Local source sections: [allocation with make](../references/types-data.md#effective-go-allocation-with-make); [nil is a valid slice](../references/types-data.md#uber-nil-is-a-valid-slice).

## R12 — Scope difference

**Effective Go:** channels:2794–2918; parallel:2999–3018; leaky_buffer:3055–3118. **Uber:** src/channel-size.md:3–7,14–25.

Prefer zero/one in Uber; larger capacity needs concrete sizing/overload rationale. EG semaphores and full/empty free list demonstrate rational reasons, not a competing default.

Local source sections: [channels](../references/concurrency-performance.md#effective-go-channels); [parallelization](../references/concurrency-performance.md#effective-go-parallelization); [a leaky buffer](../references/concurrency-performance.md#effective-go-a-leaky-buffer); [channel size is one or none](../references/concurrency-performance.md#uber-channel-size-is-one-or-none).

## R13 — Scope difference

**Effective Go:** goroutines:2745–2791; channels:2813–2825,2844–2918. **Uber:** src/goroutine-forget.md:3–22,31–76; src/goroutine-exit.md:3–32; src/goroutine-init.md:3–10,17–75.

Teaching snippets demonstrate async calls and bounds; Uber demands predictable termination or signal and wait, offers done/WaitGroup and ownership. A serve quit signal alone is not proof workers stop or join.

Local source sections: [goroutines](../references/concurrency-performance.md#effective-go-goroutines); [channels](../references/concurrency-performance.md#effective-go-channels); [dont fire and forget goroutines](../references/concurrency-performance.md#uber-dont-fire-and-forget-goroutines); [wait for goroutines to exit](../references/concurrency-performance.md#uber-wait-for-goroutines-to-exit); [no goroutines in init](../references/concurrency-performance.md#uber-no-goroutines-in-init).

## R14 — Scope difference

**Effective Go:** channels:2877–2892. **Uber:** src/test-table.md:239–265.

EG loop capture caveat is pre-Go 1.22 for range declaration; distinguish newer per-iteration variables and assignment to pre-existing loop variables. Preserve Uber prose and displayed example without silently repairing mismatch.

Local source sections: [channels](../references/concurrency-performance.md#effective-go-channels); [parallel tests](../references/style.md#uber-parallel-tests).

## R15 — Complementary

**Effective Go:** names:197–239; mixed-caps:295–301. **Uber:** src/package-name.md:3–10; src/import-alias.md:3–16,23–43; src/function-name.md:3–6.

Keep short lowercase names, meaningful aliases for collisions/declared-name mismatch, and Uber test-name underscore exception.

Local source sections: [package names](../references/style.md#uber-package-names); [function names](../references/style.md#uber-function-names); [import aliasing](../references/style.md#uber-import-aliasing).

## R16 — Complementary

**Effective Go:** formatting:82–96,129–147. **Uber:** src/intro.md:3–5,30–34; src/line-length.md:3–9; src/import-group.md:3–8; src/consistency.md:3–19.

Gofmt and tabs; no hard length limit in EG, Uber soft 99-character target not a hard limit; import groups and consistency add rules.

Local source sections: [formatting](../references/style.md#effective-go-formatting); [introduction](../references/style.md#uber-introduction); [avoid overly long lines](../references/style.md#uber-avoid-overly-long-lines); [be consistent](../references/style.md#uber-be-consistent); [import group ordering](../references/style.md#uber-import-group-ordering).

## R17 — Agreement

**Effective Go:** if:417–451. **Uber:** src/nest-less.md:3–5,29–41; src/var-scope.md:3–4,20–24,29–65.

Early error exits, flat success, narrow scope unless nesting/later access overrides. Uber Unnecessary Else separately addresses a default then optional override, not all else.

Local source sections: [if](../references/functions-errors.md#effective-go-if); [reduce nesting](../references/functions-errors.md#uber-reduce-nesting); [reduce scope of variables](../references/functions-errors.md#uber-reduce-scope-of-variables).

## R18 — Complementary

**Effective Go:** defer:855–896. **Uber:** src/defer-clean.md:3,28–49; src/exit-once.md:3–8,15–73,79–117.

Defer cleanup can be reviewed locally; retain measured nanosecond exception and exit-skips-defer with one exit site if possible; runtime panic unwinding differs from process exit.

Local source sections: [defer](../references/functions-errors.md#effective-go-defer); [defer to clean up](../references/functions-errors.md#uber-defer-to-clean-up); [exit once](../references/functions-errors.md#uber-exit-once).

## R19 — Complementary

**Effective Go:** redeclaration:455–507; constants:1798–1804. **Uber:** src/decl-group.md:72,107–108,142–175; src/global-decl.md:3–4,30–42; src/var-decl.md:3–4,24–25; src/enum-start.md:3–5,26–54.

Language mechanics vs declaration preference; adjacent variables and zero enum desirable-default exceptions. EG ByteSize blanks initial iota slot; do not invent a comparator.

Local source sections: [redeclaration and reassignment](../references/types-data.md#effective-go-redeclaration-and-reassignment); [constants](../references/types-data.md#effective-go-constants); [start enums at one](../references/types-data.md#uber-start-enums-at-one); [group similar declarations](../references/style.md#uber-group-similar-declarations); [top level variable declarations](../references/types-data.md#uber-top-level-variable-declarations); [local variable declarations](../references/types-data.md#uber-local-variable-declarations).

## R20 — Complementary

**Effective Go:** maps:1406–1424; slices:1248–1271; two_dimensional_slices:1355–1390. **Uber:** src/map-init.md:3–6,45–80; src/container-copy.md:3–42,51–100; src/container-capacity.md:9–23,67–78.

Map aliasing/capacity and deliberate mutation in caller-owned output don't oppose copying on retained/exposed boundaries; map hint differs from guaranteed slice capacity.

Local source sections: [slices](../references/types-data.md#effective-go-slices); [two dimensional slices](../references/types-data.md#effective-go-two-dimensional-slices); [maps](../references/types-data.md#effective-go-maps); [copy slices and maps at boundaries](../references/types-data.md#uber-copy-slices-and-maps-at-boundaries); [receiving slices and maps](../references/types-data.md#uber-receiving-slices-and-maps); [returning slices and maps](../references/types-data.md#uber-returning-slices-and-maps); [specifying map capacity hints](../references/concurrency-performance.md#uber-specifying-map-capacity-hints); [specifying slice capacity](../references/concurrency-performance.md#uber-specifying-slice-capacity); [initializing maps](../references/types-data.md#uber-initializing-maps).

## R21 — Agreement

**Effective Go:** pointers_vs_values:1897–1948; allocation_new:1022–1049. **Uber:** src/interface-receiver.md:3–4,23–74; src/interface-pointer.md:3–14; src/mutex-zero-value.md:3–4,26–27.

Addressable method-call shorthand is not value interface satisfaction; pointer in interface differs from pointer to interface; valid zero-value named mutex; Uber disallows embedding it.

Local source sections: [allocation with new](../references/types-data.md#effective-go-allocation-with-new); [pointers vs values](../references/types-data.md#effective-go-pointers-vs-values); [pointers to interfaces](../references/types-data.md#uber-pointers-to-interfaces); [receivers and interfaces](../references/types-data.md#uber-receivers-and-interfaces); [zero value mutexes are valid](../references/types-data.md#uber-zero-value-mutexes-are-valid).

## R22 — Complementary

**Effective Go:** generality:2118–2137. **Uber:** src/functional-option.md:86–126.

Return an interface when no exported concrete behavior needed; WithCache/WithLogger do, *Connection has different role.

Local source sections: [generality](../references/types-data.md#effective-go-generality); [functional options](../references/types-data.md#uber-functional-options).

## R23 — Complementary

**Effective Go:** errors:3124–3218; multiple-returns:752–780; blank_assign:2365–2394. **Uber:** src/error-type.md:3–32,56–74,88–137; src/error-wrap.md:3–34,41–75; src/lint.md:3–14.

Keep meaningful result with accompanying error, discard irrelevant value not error, context/operation and modern matching. Wrap only if cause part of contract; verbatim when context absent; external logging-label exception.

Local source sections: [the blank identifier in multiple assignment](../references/functions-errors.md#effective-go-the-blank-identifier-in-multiple-assignment); [errors](../references/functions-errors.md#effective-go-errors); [error types](../references/functions-errors.md#uber-error-types); [error wrapping](../references/functions-errors.md#uber-error-wrapping); [linting](../references/style.md#uber-linting).

## R24 — Complementary

**Effective Go:** sharing:2715–2732; interface_methods:2212–2233. **Uber:** src/atomic.md:3–8,18–53; src/mutex-zero-value.md:3–27,34–88.

Keep exclusively owned shared-via-channel advice and allowed locks; atomic encapsulation addresses mixed accesses and does not ban mutexes.

Local source sections: [interfaces and methods](../references/types-data.md#effective-go-interfaces-and-methods); [share by communicating](../references/concurrency-performance.md#effective-go-share-by-communicating); [zero value mutexes are valid](../references/types-data.md#uber-zero-value-mutexes-are-valid); [use gouberorgatomic](../references/concurrency-performance.md#uber-use-gouberorgatomic).

## R25 — Complementary

**Effective Go:** printing:1500–1529; conversions:1981–2005; parallel:2976–3053. **Uber:** src/performance.md:1–3; src/strconv.md:3–35; src/string-byte-slice.md:3–36.

General fmt of aggregates vs hot primitive conversion; preserve repeated conversion optimization and concurrency vs CPU parallelism.

Local source sections: [printing](../references/style.md#effective-go-printing); [conversions](../references/types-data.md#effective-go-conversions); [parallelization](../references/concurrency-performance.md#effective-go-parallelization); [performance](../references/concurrency-performance.md#uber-performance); [prefer strconv over fmt](../references/concurrency-performance.md#uber-prefer-strconv-over-fmt); [avoid repeated string to byte conversions](../references/concurrency-performance.md#uber-avoid-repeated-string-to-byte-conversions).

## R26 — Scope difference

**Effective Go:** named-results:814–852. **Uber:** src/param-naked.md:3–5,12–48.

Named results for clarity/documentation are not names for opaque call-site literals or boolean parameters.

Local source sections: [avoid naked parameters](../references/functions-errors.md#uber-avoid-naked-parameters).

## R27 — Complementary

**Effective Go:** blank_import:2434–2458. **Uber:** src/init.md:108–114.

EG blank pprof import is hook/registration exception; not permission for routine environment access or background goroutines in init.

Local source sections: [import for side effect](../references/style.md#effective-go-import-for-side-effect); [avoid init](../references/types-data.md#uber-avoid-init).

## R28 — Agreement

**Effective Go:** panic:3257–3273; web_server:3439. **Uber:** src/panic.md:49–56.

Deterministic template.Must startup-failure exception; example not a recommendation to call the QR endpoint.

Local source sections: [panic](../references/functions-errors.md#effective-go-panic); [dont panic](../references/functions-errors.md#uber-dont-panic).
