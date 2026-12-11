# Style General Guidance

These contextual suggestions are not personal preferences or requirements;
apply them only when appropriate under the dispatcher's precedence.

## Language-agnostic preferences

- Prefer concise, focused, readable code, with clarity over shortness. Use
  short, descriptive names for variables, functions, methods, and types.
- Prefer self-explanatory code; do not suggest adding comments solely for
  readability.
- Consider extracting a clearly named helper from a difficult function when it
  expresses a meaningful named concept **or** removes substantial repetition,
  and makes the whole easier to follow. Avoid extra navigation that outweighs
  the benefit. Consider early returns when they reduce nesting and improve
  readability, not when they obscure the flow.
- Leave mechanical formatting to the established formatter: do not imitate
  messy formatting or report individual auto-fixable formatting issues.
- A preference alone is not a finding: identify a concrete readability
  consequence and a proportionate improvement. Coordinate with refactoring
  review so the dispatcher synthesizes an underlying issue only once.

## Go-specific preferences

- For Go, use `gofmt` as the formatting route; idiomatic MixedCaps names and
  short, clear package names can aid consistency.

## Python-specific preferences

- For Python, `snake_case` functions and variables and `CapWords` classes can
  help. Four-space indentation, grouped imports, and a 79-character line limit
  are contextual conventions, not individual formatting findings or reasons
  to override an established formatter.
