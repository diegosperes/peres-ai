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
The script copies agents and skills after confirmation; it does **not**
merge OpenCode configuration, install Superpowers, reload OpenCode, or perform
the guided verification. Those remain separate manual steps with their applicable consent.

Before its single confirmation, the script lists agent, contract, and skill
destinations.
Declining or EOF cancels without changes.
The script skips existing agent files and skill directories, checks unsafe paths,
and stops on errors. It does not roll back; failures can leave partial results.
It reports planned, skipped, completed, failed, and unattempted item status for
agent, contract, and skill installation.

If the shell installer skips an existing `review-code` skill, it reports the
installation as incomplete. Follow the guided skill
steps below to assess a manual update: obtain separate per-file consent for
eligible maintained files, preserve customizations, and never automatically
overwrite them. The installer does not perform that update.

If the installer skips the Build agent, Build contract, or `go-taste` skill,
it warns that go-taste activation may be incomplete. Skill discovery or copied
files alone do not establish effective Build instructions or an actual lint
invocation. Use the guided agent and skill steps below to assess an update,
with specific consent for each eligible maintained file; preserve customizations
and leave an untouched skill directory unpopulated. The installer does not
perform that update or install lint tools. Existing `go-lint` installations are
not migrated or removed and may be stale; assess them separately with consent.
Skipped existing skills and contracts remain stale until separately assessed
and updated with the applicable consent; copying other files does not update them.

The `go-taste` skill's runner requires a verified `go-taste` v2.1.6 binary
on PATH with the matching `commentlint` module plugin. The runner explicitly
selects its bundled `golangci.yml`; invoking the binary directly does not imply
that config is selected. Verify provenance,
plugin loading and a real diagnostic; the version alone is insufficient, and
there is no stock-binary fallback. Building or obtaining the binary can require
downloads and other writes and needs separate authorization. The installer does
not provision it. Any binary placement or user installation upgrade requires
separate consent and authority. If the prerequisites cannot be established,
report linting blocked rather than claiming success.

An interrupted agent publication can leave the installed agent hardlinked to
an `.install.*` staging file. A retry rejects the hardlink and, when it finds
matching inode metadata, reports the exact possible staging file path. Preserve
the destination and all other files. Inspect that path and confirm it is only a
redundant link to the destination; if certain and authorized, unlink only that
staging file, then remove its directory only if empty. Never recursively delete
the staging directory. If uncertain, preserve everything and seek help before
retrying. Other hardlinks remain unsafe and are not automatically removed.

## 1. Inspect before changing anything

1. Identify the operating system, home directory, repository root, and OpenCode
   version (`opencode --version`). On Windows, `~` below means the user's
   home directory (normally `%USERPROFILE%`, or `$HOME` in PowerShell); on
   macOS/Linux it means `$HOME`. Use native path APIs or shell quoting for
   spaces. The global directory is `~/.config/opencode`.
2. This guide targets native **OpenCode V2**, with Superpowers requiring V2
   **2.0.4 or later** and Superpowers **6.4.1 or later**. V1 uses different
   agent and plugin configuration shapes; do not blindly apply this V2 template
   to V1. If the version is absent, unsupported, or cannot be established,
   report it and stop setup rather than silently upgrading or migrating.
   Consult the [migration guide](https://opencode.ai/docs/migrate-v1/).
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
5. Check Superpowers with `opencode plugin list`, applicable plugin
   configuration and discovery locations, and the native skill tool's list.
   Distinguish configured, installed, and actually loaded; report unknowns.
   Check for newer OpenCode and Superpowers releases using their official
   release information and, where supported, `opencode plugin check`. Show
   current and available versions and recommendations without updating.
   `plugin check` skips local plugins and exact revisions; compare those
   manually with upstream releases where possible and report if uncheckable.
   Git-backed dependencies may be pinned by a lockfile or cache, so a restart
   alone may not fetch a newer commit. Do not clear caches or update without
   explicit permission. Note that OpenCode's own configured update policies
   can automatically update plugins or the application; do not alter them
   silently, and disclose if automatic updates cannot be ruled out.

## 2. Copy agent definitions

Create `~/.config/opencode/agents` if absent. Copy, don't move or link, these
five files from this repository's `agents/` to that directory:

`orchestro.md`, `search.md`, `plan.md`, `review.md`, and `build.md`.

The Search, Review, Build, and Plan behavioral contracts,
`search.contract.yaml`, `review.contract.yaml`, `build.contract.yaml`, and
`plan.contract.yaml`, are copied alongside their agent files as separate
maintained artifacts. Preserve them separately from the agent files; the
installer skips existing contracts to preserve customizations.

`orchestro` is the primary entry point and required default agent. It is
read-only and can route bounded requests directly to `search`, `plan`,
`review`, or `build` without requiring brainstorming for a bounded command.
For applicable creative work it can use Superpowers brainstorming when
available; otherwise it asks the user directly for clarification when needed.
Skill discovery and availability must be verified in the target installation,
not assumed.

For coordinated work, Orchestro invokes Forge: `search` → `plan` → independent
`review` → explicit user approval of the exact plan version → `build` →
independent `review`. This gate also applies to deliverable-only plans; material
changes require a new version and renewed approval. Forge verifies approval
before dispatch and requires both an explicit user request and plan authority
for publication. Outside Forge, explicitly authorized bounded actions such as a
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

`review-code` is one discoverable skill. Its `principles`, `design-patterns`,
`smells-refactoring`, `test-cases`, and `style` directories are supporting
resources, not separate skills. Inventory applicable discovery and configuration
locations for old `review-code-principles`, `review-code-design-partners`,
`review-code-smells-refactoring`, `review-code-test-cases`, and
`review-code-style` entries, including their files and customizations. Do not
assume a missing entry at one location is absent everywhere. An inaccessible or
ambiguous location is not proof of absence.

Personal guidance lives outside installed skill directories:

- `~/.config/opencode/review-code/shared.md` applies across specialists.
- `~/.config/opencode/review-code/specialists/style.md`, `test-cases.md`,
  `principles.md`, `smells-refactoring.md`, and `design-patterns.md` apply to
  their matching specialists.

These files are optional; do not invent preferences or install repository
defaults as personal guidance. Bundled `review-code/general-preferences.md`
and each specialist's `general-preferences.md` provide separate contextual
general guidance, not personal preferences. Resolution is mandatory central guidance >
matching specialist personal guidance > shared personal guidance > evidenced
project conventions > matching specialist general guidance > shared general
guidance. Merge nonconflicting applicable rules, keeping their sources labeled. Report relevant
conflicting sources and the effective decision without unnecessarily revealing
personal content. Unreadable sources
and rules whose meaning or applicability is ambiguous are reported as
limitations; ignore unresolved rules and apply resolvable guidance normally.

The shell installer copies the bundled general files with a fresh skill, but
skips the whole existing `review-code` directory and reports the update
incomplete; it does not add the new files to that directory. Use the guided
per-file consent and customization safeguards above for any manual update.

An existing `review-code/specialists/.migration-<specialist>.pending` from an
earlier unshipped version is unresolved. Preserve the journal, destination and
remaining sources; do not inspect or change the journal. Stop and seek authorized
manual reconciliation before retrying. Effective reads and live discovery are
not established merely by copying; report them as unverified if not checked.

After copying, confirm that each installed skill directory contains its
`SKILL.md` and that every relative link in that file resolves inside the
installed skill directory. Check supporting-file links too. Report each skill
discovered, the files copied, and any overwrite or deletion that was
approved, skipped, or left incomplete.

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

## 5. Superpowers

If Superpowers is already installed, preserve its configuration and version;
do not install a duplicate. If absent, ask the user whether to install it.
If declined, skip installation and report the dependency as missing. If
accepted, follow the [official instructions](https://github.com/obra/superpowers/blob/main/.opencode/INSTALL.md)
for V2: merge this entry into the existing `plugins` array, preserving all
other entries, or create the array if absent:

```json
"superpowers@git+https://github.com/obra/superpowers.git"
```

Use the same lossless merge and conflict-consent safeguards as above. Do not
replace a differing existing `plugins` value without explicit consent; if it
cannot be safely preserved, stop. Do not remove old plugin files or symlinks
automatically. On Windows, if the Git-backed install fails, explain the
[documented npm fallback](https://github.com/obra/superpowers/blob/main/docs/README.opencode.md)
and ask separately before installing with npm or changing the entry. For V2,
the fallback config entry must be the **absolute local package directory**
containing `index.js`, not `~` or a JavaScript file path. Preserve existing
plugins and obtain consent for any conflicting change. Restart/reload only
with the user's consent, since it can affect active sessions.

## 6. Verify and report

After changes and an approved reload/restart as needed, inspect the effective
configuration in the intended project, not just the edited file. Privately
check `opencode debug config` without dumping its output; report only the
required non-secret fields and source/precedence conflicts. Check `opencode
debug agents`, all five discovered agents (`orchestro`, `search`, `plan`,
`review`, and `build`), default `orchestro`, depth 2, and that `plan` and
`build` remain enabled. Check Superpowers with `opencode plugin list` and the
skill tool; if authorized and feasible, test actual invocation. Confirm the
native skill tool lists every copied skill by its ID (not its display name),
including at least one skill that has supporting files, and verify that its
relative links resolve after installation. If authorized and feasible, check
effective preference reads and live discovery, including whether old entries
remain discoverable; otherwise report both as unverified. Preserve credentials
and do not print raw configuration or logs.

The diagnostic commands in this guide are suggestions for the target
installation, not claims that they were run or are supported there. Check
availability and non-mutating behavior before use and report unsupported or
unverified diagnostics. Check whether Forge and brainstorming are discoverable
and whether dispatch carries the explicit context; report untested behavior,
not assumed runtime success.

Report each check and its actual result, copied/skipped files, approved
conflicts, recommendations for newer versions, missing dependencies,
overrides, failures, and anything unsupported or untested. A configured plugin
is not proof it loaded; model listing is not proof of access. Do not claim
universal compatibility or successful verification where not tested.

References: [configuration](https://opencode.ai/docs/config/),
[agents](https://opencode.ai/docs/agents), [models](https://opencode.ai/docs/models),
[CLI commands](https://opencode.ai/docs/cli/commands),
[plugins](https://opencode.ai/docs/plugins/),
[skills](https://opencode.ai/docs/skills), and
[Superpowers OpenCode guide](https://github.com/obra/superpowers/blob/main/docs/README.opencode.md).
