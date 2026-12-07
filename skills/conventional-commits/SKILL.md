---
name: Conventional Commits
description: "Use when writing a commit message or committing changes, to format messages as Conventional Commits (type(scope): description)."
---

# Conventional Commits

Format every commit as:

```
<type>: <description>
```

## Types

| Type | Use for |
|---|---|
| `feat` | A new feature |
| `fix` | A bug fix |
| `docs` | Documentation only |
| `style` | Formatting or whitespace, no code behavior change |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `perf` | A performance improvement |
| `test` | Adding or fixing tests |
| `build` | Build system or dependency changes |
| `ci` | CI configuration or scripts |
| `chore` | Maintenance that fits none of the above |
| `revert` | Reverting an earlier commit |

## Scopes

Add an optional scope in parentheses after the type, as in `feat(skills): ...`. Common scopes include `agents`, `install`, `config`, and `skills`; this list is exemplary, not exhaustive. Omit the scope when the change is cross-cutting.

## Subject

- Use the imperative mood ("add", not "added").
- Prefer lowercase after the prefix.
- Do not end with a period.
- Aim for about 72 characters.

## Revert commits

Use `revert: <reverted header>` and include the body line `This reverts commit <hash>.`

## Examples

```
feat(skills): add conventional commits skill
fix(install): create the destination skill directory
docs(config): document the skills folder
refactor(agents): simplify builder permissions
```

## Checklist

1. Inspect the staged changes with `git diff --cached`.
2. Choose one primary type that matches the change.
3. Choose a scope naming the affected area, or omit it for cross-cutting work.
4. Write the message and check it against the rules above.
