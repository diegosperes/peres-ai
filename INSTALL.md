# Set up the agents in OpenCode

These instructions are for an AI assistant performing setup with the user's
permission, on Windows, macOS, or Linux. Work from this repository, not from an
assumed checkout location. Explain proposed changes and outcomes to the user.
Do not install anything, update software, overwrite an agent or skill, or change a
conflicting configuration value without the specific consent described below.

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

For **each** same-name destination that already exists, ask before overwriting,
even if it appears identical. If permission is denied or unavailable, leave it
untouched and report that the installation is incomplete. Preserve all other
files. Never modify the source definitions.

Preserve `~/.config/opencode/quality-preferences.md` if it exists, including an
empty file; only create an empty file if absent. Do not populate or overwrite
it.

## 3. Copy the skills

Create `~/.config/opencode/skills` if absent.

A skill is a directory under this repository's `skills/` that contains a
`SKILL.md`. Discover every skill at install time by listing the subdirectories
of `skills/` and treating each directory that contains a `SKILL.md` as a skill.
Do not rely on a hardcoded list in this guide: adding or removing a skill must
not require editing this file. Report any entry under `skills/` that is not a
skill directory rather than copying it blindly.

For each discovered skill:

1. Create `~/.config/opencode/skills/<skill-name>/` if absent. Before
   overwriting an existing destination file or directory, ask, even if it
   appears identical. If permission is denied or unavailable, leave that
   entry untouched and report the installation as incomplete. If an existing
   skill directory is left untouched, do not add files inside it. Consent to
   modify a directory does not by itself authorize overwriting any existing
   file. Before overwriting each existing file, obtain specific consent for
   that file unless it was explicitly included in the consent already given.
   If that file's overwrite is denied or unavailable, leave it untouched and
   report the installation as incomplete.
2. Copy the contents of `skills/<skill-name>/` into that directory, including
   supporting files and subdirectories, not only `SKILL.md`, subject to the
   consent rule above and the preference exception below. Skills may link to
   supporting files by relative path; verify those links after installation and
   report any intentionally absent preference links. Preserve all other skills
   and files.
3. Apply the review-code migration and preference rules below before copying
   its files. Never overwrite an existing preference, including an empty one,
   even with consent to overwrite other files or its containing directory.
   Copy around existing files; do not replace or remove their containing
   directories.
4. Copy, never move or link, the files. Never modify the source skill.

### Review-code migration and preferences

`review-code` is one discoverable skill. Its `principles`, `design-patterns`,
`smells-refactoring`, `test-cases`, and `style` directories are supporting
resources, not separate skills. Inventory applicable discovery and configuration
locations for old `review-code-principles`, `review-code-design-partners`,
`review-code-smells-refactoring`, `review-code-test-cases`, and
`review-code-style` entries, including their files and customizations. Do not
assume a missing entry at one location is absent everywhere. An inaccessible or
ambiguous location is not proof of absence.

For each of `style` and `test-cases`, compare the old installed
`review-code-<specialist>/personal-preference.md` with the new installed
`review-code/<specialist>/personal-preference.md` in the applicable locations.
Compare without disclosing preference contents in reports. Preserve both paths
and apply these cases independently:

- **Old only:** preserve it. Copy to the new path only with separate specific
  authority and only if the destination remains absent; never overwrite.
- **New only:** preserve it. Use it only once its effective read is verified.
- **Both identical:** preserve both. Use the new file only once its effective
  read is verified; retiring an old entry requires the safeguards below.
- **Both different:** preserve both, report the conflict without contents, ask
  the user to decide, and block the affected code-review route until resolved
  and its effective read verified.
- **Neither:** leave the preference paths absent; do not copy a repository
  default there or fabricate a user preference. Report the limitation and
  follow the specialist's no-preference guidance.

An existing file or repository default is not by itself evidence of a user's
preference. Do not copy a repository default to an absent new preference path
in place of an old preference or silently substitute it for a customization.
If a preference exists but its effective read is uncertain, block the affected
code-review route rather than claiming it was read or ignoring it. Effective
reads and live discovery remain unverified until a separately authorized
migration verifies them.

Do not remove old discovery entries automatically. Before retiring any entry,
obtain separate specific user consent and make and verify a full recoverable
copy at a user-approved location outside discovery, including customizations.
Verify the intended new installation and preservation before removal; if
inventory, safe preservation, consent, or verification is unavailable, preserve
the old entry and report migration incomplete. Installation consent alone does
not authorize migration, removal, or overwriting preferences.

After copying, confirm that each installed skill directory contains its
`SKILL.md` and that every relative link in that file resolves inside the
installed skill directory. Check supporting-file links too; report intentionally
absent preference files and their unresolved links as limitations, rather than
creating preferences to make the links resolve. Report each skill discovered,
the files copied, and any overwrite or migration that was approved, skipped,
or left incomplete.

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
relative links resolve after installation, reporting any intentionally absent
preference links as limitations. Separately authorized migration must verify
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
