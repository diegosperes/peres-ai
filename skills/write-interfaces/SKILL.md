---
name: write-interfaces
description: Use to specify interface additions, updates, and deletions in a read-only handoff based on a supplied plan and the current code.
---

# Write Interfaces

Read the supplied plan and the relevant existing code, including callers and dependencies. Use the plan to determine which interfaces need to change, and ground the specification in current signatures, behavior, and contracts.

Specify only the interface changes that are needed:

- **Additions:** List the proposed contracts, signatures, types, or boundaries and their intended callers, where known.
- **Updates:** Compare the current and planned interfaces, including changed signatures or behavior, affected callers, and compatibility effects.
- **Deletions:** Identify the interface to remove, affected callers, how they migrate or are removed, and the compatibility effects.

Include cross-component handoffs, data contracts, and error behavior only where needed. Cite precise repository-relative paths and symbols where they help locate or substantiate a change. Mark unresolved details explicitly rather than inventing requirements. Leave unaffected interfaces out, and document planned breaking changes rather than assuming compatibility must be preserved.

Return the handoff only.
