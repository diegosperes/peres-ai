# Personal style preferences

## Go

Defaults based on [Effective Go](https://go.dev/doc/effective_go) (retrieved
2026-12-09). Effective Go is a dated guide, not a substitute for the project's
own conventions.

- Format Go code with `gofmt`.
- Use MixedCaps or mixedCaps rather than underscores in names.
- Keep package names short and clear; avoid redundant names at call sites.

## Python

Defaults based on [PEP 8](https://peps.python.org/pep-0008/) (retrieved
2026-12-09).

- Use four spaces per indentation level.
- Limit lines to 79 characters.
- Group imports as standard library, third-party, then local application or
  library imports, with a blank line between groups.
- Use `snake_case` for functions and variables and `CapWords` for classes.
