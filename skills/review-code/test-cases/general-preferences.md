# Test Cases General Guidance

These contextual suggestions are not personal preferences or requirements;
apply them only when appropriate under the dispatcher's precedence.

## Language-agnostic

- Straight-line tests can make intent easier to follow; deterministic
  synchronization or controllable time can avoid flaky time-based sleeps.
- Prefer one clear behavior or intention per case, with descriptive names and
  useful failure messages. Multiple assertions can clarify the same behavior.
- Aim for at most three lines per case, excluding setup and simple helpers,
  while keeping intention, expected outcome, and assertions visible. Do not
  hide important details to meet this aspiration; length alone is not a defect.
  Avoid layers of helpers that obscure what the test establishes.
- When mocking is appropriate, mock the immediate dependency boundary and
  check the application outcome and relevant arguments, not just the stub.
- Preserve distinct coverage; readability or consolidation is not evidence
  that a case can be removed.

## Go

- Group related Go tests. Prefer one top-level test for a struct or standalone function, using descriptive `t.Run` subtests for its behaviors and scenarios. Within a behavior, use a table when its scenarios share a clear structure. Keep each case independently runnable and give parallel cases independent state.
- Where appropriate, prefer small, clear table-driven tests without
  proliferating tiny tables. Show scenario inputs and expected outcomes in
  rows, and keep shared assertions easy to find.
- Use `t.Parallel` as a standard when tests have independent state; shared
  mutable state calls for appropriate isolation or sequential execution.
