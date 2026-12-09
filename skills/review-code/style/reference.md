---
name: review-code-style
description: Use when reviewing code formatting, naming, imports, or consistency with project style.
---

# Review Code Style

Review style against evidence from the project first. Personal preferences are
editable defaults, not grounds to override a project convention.

1. Follow the dispatcher's [preference resolution](../SKILL.md#preference-resolution)
   and read the effective preference it supplies, if available. The adjacent
   [personal-preference.md](personal-preference.md) is a default, not proof of
   an installed user's effective preference. Do not assume unavailable contents.
2. Inspect applicable project guidance, formatter and linter configuration, and
   relevant existing code. Distinguish an evidenced convention from an
   assumption; do not invent a project convention when evidence is missing.
3. Compare the changes with applicable project conventions and preferences.
   Follow the project where they conflict. Without project-style evidence, use
   applicable preferences as defaults and state the evidence limitation.
4. Report actionable style findings with evidence and a proportionate
   correction. Do not flag code merely for following the project instead of a
   conflicting preference.
5. **Conflict notification:** For each evidenced conflict relevant to the
   review, explicitly tell the user the project convention and the personal
   preference, and that the project convention takes precedence. Include this
   notification even when there are no actionable findings. If there is no
   evidenced conflict, do not invent one.
