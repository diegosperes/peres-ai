# Set up the agents in OpenCode

These instructions are for an AI assistant performing setup with the user's
permission, on Windows, macOS, or Linux. Work from this repository, not from an
assumed checkout location. Explain proposed changes and outcomes to the user.
Do not install anything, update software, overwrite an agent or skill, or change a
conflicting configuration value without the specific consent described below.

## Installation routes

The numbered steps are a **guided, manual** installation; the assistant must
perform the steps and obtain the specified consent. Alternatively, on a
supported POSIX shell, the user can run `sh install.sh` from this repository.
**Warning: `sh install.sh` overwrites matching bundled agent and
contract files and deletes and replaces each matching bundled skill directory
in its entirety. Custom files, personal preferences, and other destination-only
contents inside those skill directories are lost. There is no backup.** Preserve
anything you need before running it.

Before making changes, the script warns and asks for confirmation. Enter `y` or
`yes` (case-insensitive) to proceed. No, an empty or unrecognized answer, or EOF
cancels without filesystem writes, including directory creation.

The script does **not**
merge OpenCode configuration, install Superpowers, reload OpenCode, or perform
the guided verification. Those remain separate manual steps with their applicable consent.

Unrelated agent files, unrelated skill directories, and external review-code
preferences are left untouched. The script does not check paths or symlinks,
block on migration journals, stage changes, or roll back; errors can leave
partial results. The guided manual route below has different preservation and
consent rules and does not describe safeguards implemented by the script.

## 1. Inspect before changing anything

1. Identify the operating system, home directory, repository root, and OpenCode
   version (`opencode --version`). On Windows, `~` below means the user's
   home directory (normally `%USERPROFILE%`, or `$HOME` in PowerShell); on
   macOS/Linux it means `$HOME`. Use native path APIs or shell quoting for
   spaces. The global directory is `~/.config/opencode`.
2. This guide targets native **OpenCode V2** configuration. V1 uses different
   agent and plugin configuration shapes; do not blindly apply this V2 template
   to V1. Establish the installed OpenCode version and report it. If the version
   or configuration format cannot be established, stop before making changes;
   do not silently upgrade OpenCode or migrate a V1 configuration. Consult the
   [migration guide](https://opencode.ai/docs/migrate-v1/) when a V1 migration
   is separately authorized. Superpowers is optional and has no version
   prerequisite for this native workflow.
3. Inspect existing global `opencode.json` and `opencode.jsonc`, other
   applicable project, system and managed configuration, and existing global
   agents, skills, and plugins. OpenCode merges configuration from multiple locations;
   higher-priority settings may override global values. Check `opencode debug
   config` and `opencode debug agents` if supported by the installed version.
   **Never dump raw debug config output into chat, logs, or a file:** it may
   include credentials or substituted secret values. Inspect privately and
   report only redacted findings. Do not expose credentials or environment/file
   substitutions in any command output or conflict description.
4. Check available models with `opencode models` or the interactive `/models`.
   A listing alone does not prove invocation works. Report any uncertainty
   about model availability; do not silently change the user's model settings.
5. Inspect applicable plugin configuration and discovery locations, and the
   native skill tool's list. Distinguish configured, installed, and actually
   loaded; report unknowns. No Superpowers installation, version check, release
   lookup, or update is required for this native workflow. Do not remove a
   plugin registration, clear caches, or update OpenCode or plugins unless the
   requested change and applicable consent explicitly authorize it. Disclose if
   configured automatic updates cannot be ruled out.

## 2. Copy agent definitions

Create `~/.config/opencode/agents` if absent. Copy, don't move or link, these
five files from this repository's `agents/` to that directory:

`orchestro.md`, `search.md`, `plan.md`, `review.md`, and `build.md`.

The Search, Review, Build, and Plan behavioral contracts,
`search.contract.yaml`, `review.contract.yaml`, `build.contract.yaml`, and
`plan.contract.yaml`, are copied alongside their agent files as separate
maintained artifacts. Preserve them separately from the agent files. The shell
installer overwrites matching contracts; the manual rules below apply only to
the guided route.

`orchestro` is the primary entry point and required default agent. It is
read-only and can route bounded requests directly to `search`, `plan`,
`review`, or `build` without requiring brainstorming for a bounded command.
For creative or underspecified work it uses native clarification of goals,
constraints, acceptance criteria, and design discussion when needed. Independent
tasks may be parallelized only with disjoint whole-path ownership, including
generated outputs and shared artifacts; dependencies and conflicts are
serialized. Native orchestration does not depend on Superpowers and is not
equivalent to every one of its skills. Removing an existing Superpowers plugin
registration may make a cached installation and its skills unavailable; this
change does not delete cached files. Retain evidence-based debugging and
appropriate test-first practices without claiming the native workflow reproduces
every external skill.

For coordinated work, Orchestro invokes Forge. Its authoritative workflow is
`skills/forge/ForgeReviewPolicy.tla`, interpreted and applied by the agent.
Before that workflow the invoking agent runs the bundled `grilling` skill to
define and obtain explicit user confirmation of activity scope. Missing or
incomplete grilling blocks the workflow; only the invoking agent talks to the
user, not workers. Higher-priority instructions and Orchestro's worker authority
govern the upstream skill. This gate does not apply to bounded work outside Forge.
Forge preserves independent review, applicable approval of the exact plan
version (including deliverable-only work), and user authorization and plan
authority for publication. Material changes require appropriate review and
renewed approval. Outside Forge, explicitly authorized bounded actions such as a
git push or PR comment can be delegated without a plan; credentials and
capability must not be assumed. Search remains evidence-only, Plan tool-free,
Review read-only, and Build works within supplied authorization and ownership.

Always preserve customized agent files; never overwrite them, even with consent.
If a same-name destination cannot safely be distinguished from a customization,
skip it and report the installation as incomplete. For each existing file
established to be non-custom and maintained, obtain specific consent before
overwriting, even if it appears identical. If consent is denied or unavailable,
leave it untouched and report the installation as incomplete. Preserve all
other files. Never modify the source definitions.

## 3. Copy the skills

Create `~/.config/opencode/skills` if absent.

A skill is a directory under this repository's `skills/` that contains a
`SKILL.md`. Discover every skill at install time by listing the subdirectories
of `skills/` and treating each directory that contains a `SKILL.md` as a skill.
Do not rely on a hardcoded list in this guide: adding or removing a skill must
not require editing this file. Report any entry under `skills/` that is not a
skill directory rather than copying it blindly.

For each discovered skill:

1. Create `~/.config/opencode/skills/<skill-name>/` if absent. Always preserve
   customized files; never overwrite them, even with consent. If a file cannot
   be distinguished safely from a customization, skip it and report the
   installation as incomplete. For each existing file established to be
   non-custom and maintained, obtain specific consent before overwriting it,
   even if it appears identical. If consent is denied or unavailable, leave it
   untouched and report the installation as incomplete. Do not replace or remove
   an existing directory to update its contents; consent to modify a directory
   does not authorize overwriting any file. If an existing skill directory is
   left untouched, do not add files inside it.
2. Copy the contents of `skills/<skill-name>/` into that directory, including
   supporting files and subdirectories, not only `SKILL.md`, subject to the
   consent rule above and the preference rules below. Skills may link to
   supporting files by relative path; verify those links after installation.
   Preserve all other skills and files.
3. Apply the review-code preference rules below before copying
   its files. Preserve personal customizations, including empty preferences;
   do not replace or remove their containing directories.
4. Copy, never move or link, the files. Never modify the source skill.

### Review-code preferences

`review-code` is one discoverable skill. Its `principle`,
`test-cases`, and `style` directories are supporting
resources, not separate skills. Inventory applicable discovery and configuration
locations for old `review-code-principles`, `review-code-design-partners`,
`review-code-smells-refactoring`, `review-code-test-cases`, and
`review-code-style` entries, including their files and customizations. Do not
assume a missing entry at one location is absent everywhere. An inaccessible or
ambiguous location is not proof of absence.

Optional external personal files, including those under
`~/.config/opencode/review-code/`, must be preserved but are not read as
review guidance. Bundled `review-code/general-preferences.md` and each
specialist's matching `general-preferences.md` provide contextual general
guidance. Resolution is mandatory central guidance > evidenced project
conventions > matching specialist general guidance > shared general guidance.
Merge nonconflicting applicable rules, keeping their sources labeled. Report relevant
conflicting sources and the effective decision. Unreadable sources
and rules whose meaning or applicability is ambiguous are reported as
limitations; ignore unresolved rules and apply resolvable guidance normally.

The shell installer replaces the entire existing `review-code` skill directory,
including its bundled general files and any custom files within it. Use the
guided per-file consent and customization safeguards above for a manual update.

An existing `review-code/specialists/.migration-<specialist>.pending` from an
earlier unshipped version is unresolved. For the guided route, preserve the
journal, destination and remaining sources; do not inspect or change the journal.
Stop and seek authorized manual reconciliation before proceeding. The shell
installer does not check for or block on journals. Effective reads and live discovery are
not established merely by copying; report them as unverified if not checked.

After copying, confirm that each installed skill directory contains its
`SKILL.md` and that every relative link in that file resolves inside the
installed skill directory. Check supporting-file links too. Report each skill
discovered, the files copied, and any overwrite or deletion that was
approved, skipped, or left incomplete.

The bundled `grilling` skill is unmodified upstream content from
[`skills/productivity/grilling/SKILL.md`](https://github.com/mattpocock/skills/blob/dc4eb4d7e5e8c7a6720fb10d7823984ad11b49bf/skills/productivity/grilling/SKILL.md)
at commit `dc4eb4d7e5e8c7a6720fb10d7823984ad11b49bf`. Its MIT notice is
included in `skills/grilling/LICENSE`. Bundling does not establish runtime
discovery or successful invocation; verify those in the target installation.

## 4. Merge the configuration

Read the repository's `opencode.template.json` as the authoritative source.
Its required V2 settings are:

```json
{
  "default_agent": "orchestro",
  "experimental": {
    "subagent_depth": 2
  }
}
```

Merge these individual leaves into the appropriate existing global
`~/.config/opencode/opencode.json` or `opencode.jsonc`, creating
`opencode.json` only if neither exists. Do not replace entire nested objects.
If both files exist, or legacy V1 fields, duplicate keys, incompatible types,
or other config layers make the intended target or behavior ambiguous, inspect
the documented precedence and stop if safe preservation cannot be established.
Do not migrate unrelated V1 settings.

Inspect every applicable configuration layer for `agents.plan.disabled` and
`agents.build.disabled`. `plan` and `build` are required Forge pipeline members and
must not be disabled: disabling either breaks the coordinated pipeline. If either value
disables the agent, report the exact key path and conflicting value with
sensitive context redacted, and obtain explicit consent to remove the entry
or set it to a value that does not disable the agent. If consent is refused or
unavailable, stop that configuration change, leave the value intact, and
report installation incomplete because the pipeline would be broken. Do not
silently remove other agent entries.

Preserve unrelated keys, values, embedded credentials, substitutions, plugin
entries, comments and trailing commas. Use a format-aware, lossless JSON/JSONC
edit; do not parse and stringify JSONC if that loses comments or formatting.
Before writing, validate the proposed result and confirm all unrelated data
will remain intact. If parsing, safe editing, precedence, or preservation is
uncertain, **stop without writing that config** and explain the limitation.
Do not create backups by default.

For every existing required key with a differing value, describe the key and
proposed change with any sensitive values redacted, and obtain explicit
consent before changing it. If consent is refused or unavailable, stop the
configuration change, preserving the original. Existing equal values need no
change. Apply the same consent rule to any other differing existing key
needed for this setup; never print secrets in a prompt or report.

## 5. Native orchestration and plugin configuration

No Superpowers installation, version, release lookup, or skill is required for
setup. If the specifically authorized migration removes the Superpowers plugin
registration, an existing cached Superpowers installation and its skills may
become unavailable; cached files are not deleted. The Orchestro agent provides
native clarification and coordinates independent work
by explicit disjoint whole-path ownership; shared mutable artifacts and dependent
work are serialized. Preserve Forge, grilling, independent review, applicable
approval gates, and existing agent authorization boundaries. This native workflow
is not a claim of equivalence to every Superpowers capability. Plugin removal
does not delete cached files or establish that those skills remain discoverable.
Continue using evidence-based debugging, root-cause analysis, appropriate
test-first work, regression tests, and verification before completion claims.

The global configuration may contain unrelated plugins. Preserve all unrelated
plugin entries, comments, and configuration; only remove a specifically approved
Superpowers registration when that is the requested change. Never assume a
configured plugin is loaded or that a cache is deleted.

## 6. Verify and report

After changes and an approved reload/restart as needed, inspect the effective
configuration in the intended project, not just the edited file. Privately
check `opencode debug config` without dumping its output; report only the
required non-secret fields and source/precedence conflicts. Check `opencode
debug agents`, all five discovered agents (`orchestro`, `search`, `plan`,
`review`, and `build`), default `orchestro`, depth 2, and that `plan` and
`build` remain enabled. Check native Forge, grilling, and relevant skill availability; if authorized and feasible, test actual invocation. Confirm the
native skill tool lists every copied skill by its ID (not its display name),
including at least one skill that has supporting files, and verify that its
relative links resolve after installation. If authorized and feasible, check
effective preference reads and live discovery, including whether old entries
remain discoverable; otherwise report both as unverified. Preserve credentials
and do not print raw configuration or logs.

The diagnostic commands in this guide are suggestions for the target
installation, not claims that they were run or are supported there. Check
availability and non-mutating behavior before use and report unsupported or
unverified diagnostics. Check whether Forge and grilling are discoverable and whether dispatch carries
the explicit context, including disjoint ownership for concurrent tasks; report
untested behavior, not assumed runtime success.

Report each check and its actual result, copied/skipped files, approved
conflicts, the established OpenCode version and any update recommendations
actually assessed, missing dependencies, overrides, failures, and anything
unsupported or untested. No Superpowers release recommendation is implied when
no release check was performed. A configured plugin is not proof it loaded;
model listing is not proof of access. Do not claim universal compatibility or
successful verification where not tested.

References: [configuration](https://opencode.ai/docs/config/),
[agents](https://opencode.ai/docs/agents), [models](https://opencode.ai/docs/models),
[CLI commands](https://opencode.ai/docs/cli/commands),
[plugins](https://opencode.ai/docs/plugins/),
[skills](https://opencode.ai/docs/skills), and
[Superpowers OpenCode guide](https://github.com/obra/superpowers/blob/main/docs/README.opencode.md).
