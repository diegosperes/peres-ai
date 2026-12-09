# Personal test-case preferences

- Each test case has cyclomatic complexity 1: prefer straight-line test cases
  over branching or loops within a test case.
- Do not use time-based sleeps in test cases or their helpers. Where appropriate
  and supported by the language and framework, use deterministic
  synchronization or controllable time instead.
