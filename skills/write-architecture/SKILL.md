---
name: write-architecture
description: Use when creating or materially updating docs/architecture.md, an evidence-based overview of the project's major interfaces, external dependencies, data stores, and top-level structure. Leave existing documentation unchanged unless there is a material change or correction.
---

# Write Architecture

Create or update `docs/architecture.md` in the target project. Write for a reader who needs to understand what the project does and where its major interfaces and components live.

1. Read any existing `docs/architecture.md`. Verify the project name, major features, interfaces, storage, and directory layout against repository evidence: manifests and entry points, route registrations and handlers, integration code, schemas or migrations, and the top-level tree. Do not infer a stack or feature from a name alone.
2. Record only substantive, stable details. For endpoints, put the HTTP method and route pattern (such as `GET /items/{id}`) in **URL**, and the handler in **Code interface**. For downstreams, list external systems the project depends on and point to the client, adapter, or call boundary. Use exact repository-relative paths and add a symbol when it helps locate the interface. For data stores, list storage and major tables or collections, not fields. Describe what each relevant top-level directory owns without recursing.
3. Use `Unknown` when evidence is insufficient and `Not applicable` when evidence confirms a section does not apply. Do not guess or include secrets, credentials, or private deployment details.
4. Update in place and preserve accurate content and ordering. Change the document only when a material change or correction affects the architecture, major features, interfaces, dependencies, storage, or top-level structure. Leave it untouched for small or medium changes that do not affect that picture, unrelated work, routine refactors, or cosmetic edits.

## Template

```markdown
# <Project name>

<Brief executive overview of what the project does and its most important features.>

## Endpoints

| URL | Description | Code interface |
| --- | --- | --- |
| `<METHOD /route>` | <What it provides> | `<repo-relative/path>` — `<handler>` |

## Downstreams

| Name | Description | Code interface |
| --- | --- | --- |
| <System or service> | <Why the project depends on it> | `<repo-relative/path>` — `<client or adapter>` |

## Data Stores

| Storage | Major tables or collections |
| --- | --- |
| <Store> | <Major tables or collections> |

## Structure

- `<top-level-directory>/` — <What it owns>
```
