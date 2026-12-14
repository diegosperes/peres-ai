# Test Cases General Guidance

## Language-agnostic

- Establish expected behavior independently of implementation from available
  requirements, contracts, risks, and regression evidence; note uncertainty.
  Let evidenced risks guide normal, boundary, failure, and regression coverage.
- Check that assertions distinguish required outcomes from plausible errors.
  When appropriate, mock the immediate dependency boundary and check the
  application outcome and relevant arguments, not just the stub; excessive
  mocking can hide interactions or failures.
- Preserve distinct coverage: evidence is required before recommending deletion
  or consolidation; it must show that required distinct coverage will remain.
  Repetition or readability alone is not evidence; check available contracts,
  history, and regression context. If significance is unknown, seek evidence or
  suggest characterization, and do not claim removal is safe.
- Favor reliable, isolated tests with clear intent: one behavior per case,
  descriptive names, useful failure messages, and visible setup and assertions.
  Multiple assertions can clarify one behavior. Prefer deterministic
  synchronization or controllable time over flaky sleeps.
- Aim for at most three lines per case, excluding setup and simple helpers,
  while keeping intention, expected outcome, and assertions visible. Do not
  hide details behind helpers to meet this aspiration; length alone is not a
  defect.

## Go

- Group related tests; prefer one top-level test per struct or standalone
  function, with descriptive `t.Run` subtests. Where scenarios share a clear
  structure, prefer a small table showing inputs and expected outcomes, with
  shared assertions easy to find; avoid proliferating tiny tables.
- Keep cases independently runnable and use `t.Parallel` as a standard when
  state is independent. Isolate shared mutable state or run sequentially.
