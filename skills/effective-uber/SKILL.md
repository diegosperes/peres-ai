---
name: effective-uber
description: Use when writing, reviewing, or refactoring Go.
---

# Effective Uber

Use this skill as a local Go reference. For a review, identify the actual
language version, API contract, and ownership boundary; load the relevant
section, then apply the rule with its exceptions. Prefer Uber only where the
recommendations genuinely overlap and disagree. Preserve Effective Go's
language mechanics and complementary advice; read its older idioms with the
version notes rather than treating them as current defaults.

## Find guidance and examples

Each topic starts with practical guidance and a linked table of contents with
line numbers for direct file reads.

| Need | Read locally |
|---|---|
| Formatting, doc comments, naming, imports, package style, test tables, linters | [Style and testing](references/style.md) |
| Declarations, values, slices and maps, interfaces, embedding, initialization, time | [Types and data](references/types-data.md) |
| Control flow, results, errors, cleanup, process exit and panic | [Functions and errors](references/functions-errors.md) |
| Ownership, worker lifetime, channel sizing, atomicity, parallelism and hot paths | [Concurrency and performance](references/concurrency-performance.md) |

Common review questions: [copy inputs](references/types-data.md#uber-receiving-slices-and-maps)
and [snapshots](references/types-data.md#uber-returning-slices-and-maps);
[defer cleanup](references/functions-errors.md#uber-defer-to-clean-up);
[signal workers to stop when needed](references/concurrency-performance.md#uber-dont-fire-and-forget-goroutines)
and [wait for completion either way](references/concurrency-performance.md#uber-wait-for-goroutines-to-exit);
[public embedding](references/types-data.md#uber-avoid-embedding-types-in-public-structs)
versus [Effective Go's Job and interface composition](references/types-data.md#effective-go-embedding);
[zero-default enums](references/types-data.md#uber-start-enums-at-one);
[range capture](references/concurrency-performance.md#effective-go-channels);
[time instants](references/types-data.md#uber-use-timetime-for-instants-of-time);
[handle errors once](references/functions-errors.md#uber-handle-errors-once)
versus [the Chmod illustration](references/functions-errors.md#effective-go-if);
[the archival QR server](references/functions-errors.md#effective-go-a-web-server).

## Apply and explain the guidance

Keep any exception that changes the decision next to the default in your
review checklist. For [deferred cleanup](references/functions-errors.md#uber-defer-to-clean-up),
defer cleanup after successful acquisition; consider omitting `defer` for
performance only if measurements show that the function runs on the order of
nanoseconds. Do not omit it on assumed overhead alone.

When presenting an example, briefly say what it shows and what it does not.
For goroutine shutdown, name both steps separately:
1. **Signal stop if needed.** If the worker cannot be expected to exit predictably,
   [request that it stop](references/concurrency-performance.md#uber-dont-fire-and-forget-goroutines).
2. **Wait for completion either way.** The [single-goroutine example](references/concurrency-performance.md#uber-wait-for-goroutines-to-exit)
   shows only the wait: the caller receives from `done`, which the worker
   closes on exit. That receive does not signal stop.

Quote only the original code and labels from the relevant section. If a
good/bad pair is absent, say so and leave any unpaired example as authored.
Many examples are fragments, not runnable programs. Do not contact services
mentioned by archival examples. Report anything you could not verify from
the local material instead of reconstructing a source example from memory.

[Offline provenance and comparison index](provenance/sources.md) ·
[Attribution and licenses](licenses/NOTICE.md)
