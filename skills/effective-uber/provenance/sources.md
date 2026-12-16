# Offline provenance

This index identifies the frozen originals and how to trace their adapted text,
examples, labels, and qualifications. All links navigate within the skill.
The upstream file paths and line numbers are historical source locators, not
installation requirements.

## Pinned originals

| ID | Work and source path | Revision |
|---|---|---|
| EG | Effective Go, Go website repository, `_content/doc/effective_go.html` and its six code inclusions from five files under `_content/doc/progs/` | `52749b6d9f44f5c99e9b209ce5399b5da6157e3c` |
| UG | Uber Go Style Guide, rendered `style.md` | `37c45b52bf9adf36ccff5db54187cdf4d45e0cc9` |
| US | Uber Go Style Guide, authored `src/` tree: 59 chapter files and 3 generator/structural files | `37c45b52bf9adf36ccff5db54187cdf4d45e0cc9` |

The Uber authored chapters reproduce the rendered guide. Corresponding records
share the same destination, not two copies of an example. The rendered table of
contents, link definitions, generator-only files, layout markup, and hidden TODOs
are not extra guidance or examples.

## Follow a recommendation or example

- [Coverage](coverage.tsv) starts with the frozen source, source span and
  fragment ID, and gives a local destination, heading anchor and line range.
  Multiple fragments can map to the same paragraph. Qualification and exception
  fields point to related fragment IDs; read the whole paragraph and section,
  not the row in isolation.
- [Destination index](destinations.tsv) runs in the other direction. Use the local
  topic path and line span to find source atom IDs, example IDs and comparison
  references. A reference of the form `EG:start:end` points into the pinned
  Effective Go article; `US:path:start:end` points into a pinned Uber chapter.
- [Comparisons](comparisons.md) explains where Uber takes priority, where the
  guidance is compatible, and where it applies in different circumstances.
- [Examples](examples.tsv) preserves original locators, labels, group and pair
  status, source and destination digests, and any representation change.
  `destination_lines` includes the opening and closing fence for blocks;
  inline columns identify the opening backtick. [Section pairs](section-pairs.tsv)
  records whether a labeled good/bad pair actually exists. In its `example_ids`
  column, `-` means no example or inline-code records for that section, not an
  example ID. An unlabeled example in a section with a pair does not itself
  acquire a label or counterpart.
- [Uber example equivalence](uber-example-equivalence.tsv) supplies the
  authored and rendered locator for every Uber code block and inline mention.
  [Uber source files](uber-source-files.tsv) lists all 62 file classifications.

## Quick example traces

| Look for | Original evidence | Local excerpt |
|---|---|---|
| Copying inputs and snapshots | `US-X0027`–`US-X0030`, `src/container-copy.md:17–43,61–101` | [Receiving slices and maps](../references/types-data.md#uber-receiving-slices-and-maps) and [returning them](../references/types-data.md#uber-returning-slices-and-maps) |
| Deferred cleanup | `US-X0031` and `US-X0032`, `src/defer-clean.md:10–40` | [Defer to Clean Up](../references/functions-errors.md#uber-defer-to-clean-up) |
| Public struct embedding | `EG-X0589`, `EG-X0597`, `EG-X0601`, `EG-X0602`, article lines 2642–2673; `US-X0155` and `US-X0156`, `src/embed-public.md:31–55` | [Effective Go's Job excerpts, no labeled pair](../references/types-data.md#effective-go-embedding) and [Uber's comparison](../references/types-data.md#uber-avoid-embedding-types-in-public-structs) |
| Desirable zero enum | `US-X0040`, `src/enum-start.md:44–54`, an unlabeled `LogOutput` example separate from the `Operation` pair | [Start Enums at One, including exception](../references/types-data.md#uber-start-enums-at-one) |
| Range capture | `EG-X0635`, article lines 2877–2886; the pre–Go 1.22 note is at 2888–2892 | [Channels](../references/concurrency-performance.md#effective-go-channels) |
| Time instants | Bad `US-X0046` at `src/time.md:32–36`; Good `US-X0047` at 40–44 | [Use time.Time for instants](../references/types-data.md#uber-use-timetime-for-instants-of-time) |
| Request a stop, then wait | Good `US-X0211`, `src/goroutine-forget.md:42–65`; rendered `UG-X0211`, `style.md:1997–2020` | [Signal stop and wait are separate steps](../references/concurrency-performance.md#uber-dont-fire-and-forget-goroutines) |
| Wait for one goroutine, without signaling stop | `US-X0217`, `src/goroutine-exit.md:23–32`; rendered `UG-X0217`, `style.md:2058–2067` | [Wait for goroutines to exit](../references/concurrency-performance.md#uber-wait-for-goroutines-to-exit) |
| Log and return | `EG-X0087`, article lines 410–415; `US-X0127`, `src/error-once.md:37–44` | [Effective Go if initializer](../references/functions-errors.md#effective-go-if) and [Uber Handle Errors Once](../references/functions-errors.md#uber-handle-errors-once) |
| QR server | `EG-X0728`, article line 3439 includes `_content/doc/progs/eff_qr.go:5–50`; `EG-X0727` traces the surrounding identifier | [Original QR program and mandatory service label](../references/functions-errors.md#effective-go-a-web-server) |

## Example representation and offline use

Go HTML entities, template display quoting and publisher PRE markup are
extracted as displayed; publisher code includes use the original selected
range and rendering. For `EG-X0635` only, the Markdown fence separator is an
extra framing newline, recorded separately from the source digest.
For `EG-X0739`, `EG-X0740`, and `EG-X0742`, only publisher quoting is
removed. Uber's surrounding fences and code indentation relative to Markdown
lists are markup; table captions and original code comments remain the source's.

The QR image depends on an external chart service. `EG-X0727` is accounted for
by an offline explanation and the exact host in the original `EG-X0728` code,
not by repeating the address in guidance. No endpoint is needed to read or use
the skill. The hypothetical `emitMetrics`, `Send`, and `db.Open` calls
(`US-X0132`, `US-X0276`–`US-X0277`, `US-X0389`–`US-X0390`) have unspecified
implementations; those fragments do not establish a real external service or
promise offline execution. The test fixture that parses host/port strings does
not connect to them.

See [attribution and licenses](../licenses/NOTICE.md) or return to the
[skill entry](../SKILL.md).
