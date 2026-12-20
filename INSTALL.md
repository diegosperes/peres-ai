# Set up the agents in OpenCode

These instructions are for an AI assistant performing setup or upgrades with
the user's permission, on Windows, macOS, or Linux. Work from the checkout
being installed, not from an assumed location. Explain proposed changes and
outcomes to the user.
Do not install anything, update software, overwrite an agent or skill, or change a
conflicting configuration value without the specific consent described below.

## Installation routes

The numbered steps are a **guided, manual** installation; the assistant must
perform the steps and obtain the specified consent. Alternatively, on a
supported POSIX shell, the user can run `sh install.sh` from this repository.
The script copies `agents/*.md` and the four legacy contracts listed below to
`$HOME/.config/opencode/agents`, and discovers skills from the checkout at run
time, copying them to `$HOME/.config/opencode/skills`.

**Warning: `sh install.sh` overwrites matching bundled agent and
contract files and deletes and replaces each matching bundled skill directory
in its entirety. Custom files, personal preferences, and other destination-only
contents inside those skill directories are lost. There is no backup.** Preserve
anything you need before running it.

Before making changes, the script warns and asks for confirmation. Enter `y` or
`yes` (case-insensitive) to proceed. No, an empty or unrecognized answer, or EOF
cancels without filesystem writes, including directory creation.

The script does **not** apply `opencode.template.json` or otherwise change
OpenCode configuration, install Superpowers, reload OpenCode, or perform the
guided verification. Applying the intended default agent is a separate step
with its own consent (see step 4). On upgrade, destination-only agent files,
including old agent definitions from prior installs, are not removed. They may
still be discoverable. Unrelated skill directories and external `review-code`
preferences are also left untouched. The script does not check paths or
symlinks, block on migration journals, stage changes, or roll back; errors can
leave partial results. The guided manual route below has different preservation
and consent rules.

## 1. Inspect before changing anything

1. Identify the operating system, home directory, repository root, and OpenCode
   version (`opencode --version`). On Windows, `~` below means the user's
   home directory (normally `%USERPROFILE%`, or `$HOME` in PowerShell); on
   macOS/Linux it means `$HOME`. Use native path APIs or shell quoting for
   spaces. The installer targets `~/.config/opencode`; confirm the target
   OpenCode instance reads that location.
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

Create `~/.config/opencode/agents` if absent. Copy, don't move or link, the six
current Markdown definitions from this repository's `agents/` directory:

| File | Declared mode and role | Configured model |
| --- | --- | --- |
| `main.md` | Primary and intended default; general-purpose agent that delegates software work to Orchestro unless asked to do it directly | `openai/gpt-6.1-terra#high` |
| `orchestro.md` | Primary or subagent; read-only software coordinator | `openai/gpt-6.1-terra#high` |
| `product-manager.md` | Subagent; senior product manager | `openai/gpt-6.1-terra#high` |
| `software-architect.md` | Subagent; senior software architect | `openai/gpt-6.3-astra#medium` |
| `software-engineer.md` | Subagent; senior software engineer | `openai/gpt-6.2-sol#high` |
| `sdet-quality-assurance.md` | Subagent; senior SDET quality assurance professional | `openai/gpt-6-luna#high` |

Main handles non-software work directly and permits `orchestro` as its only
subagent. Orchestro's front matter denies by default and allows reading,
globbing, grepping, external-directory access, questions, and skills. Reads
matching `*.env` or `*.env.*` ask for permission, with an allow rule for
`*.env.example`. Its named subagent allowances are `software-architect`,
`software-engineer`, and `sdet-quality-assurance`. All four professional subagents
declare wildcard tool permissions; that is not user authorization to change or
publish anything. These settings describe the source files, not proof of
effective permissions, model access, or dispatch in a target installation.

Also copy `search.contract.yaml`, `plan.contract.yaml`, `review.contract.yaml`,
and `build.contract.yaml` alongside the definitions. The installer still copies
these separate legacy contracts. They do not install agents by those names or
define the current Forge roles. Do not copy old definitions from elsewhere to
fill these names or remove destination-only definitions as part of setup.

Always preserve customized agent and contract files; never overwrite them, even
with consent. If a same-name destination cannot safely be distinguished from a
customization, skip it and report the installation as incomplete. For each
existing file established to be non-custom and maintained, obtain specific
consent before overwriting, even if it appears identical. If consent is denied
or unavailable, leave it untouched and report the installation as incomplete.
Preserve all other files. Never modify the source definitions.

## 3. Copy the skills

Create `~/.config/opencode/skills` if absent.

A skill is an immediate subdirectory under this repository's `skills/` with a
`SKILL.md` file. Discover skills from the source checkout at install time; the
script scans `skills/*` and skips entries without a `SKILL.md` file. For the
manual route, report non-skill entries instead of copying them blindly.

For orientation, the current working tree has the directories
`conventional-commits`, `effective-uber`, `forge`, `grilling`, `review-code`,
`write-architecture`, `write-execution-plan`, and `write-interfaces`.
`write-architecture`, for creating or materially updating `docs/architecture.md`
in a target project, is untracked in this working tree and is copied only when
present in the checkout being installed. `write-interfaces` returns a read-only
interface-change specification, and `write-execution-plan` turns tasks in an
existing plan into individual execution-plan files. Directory and front-matter
names can differ (for example, `forge` and `Forge`); verify what the target
runtime exposes rather than treating this inventory as an install manifest.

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

The current skill still asks for three independent `review` agents and refers
to the Review contract, but this checkout provides no `review` agent
definition. The contract alone does not make that worker available, and the
role-based definitions are not drop-in replacements. If required workers or
parallel dispatch are unavailable, the skill calls for reporting the review
incomplete. Copying or discovering the skill does not resolve this gap.

Optional external personal files, including those under
`~/.config/opencode/review-code/`, must be preserved. The bundled skill does
not instruct workers to read those files. It points to
`skills/review-code/general-preferences.md` and each specialist's matching
`general-preferences.md`. If checking effective guidance, keep sources labeled,
report relevant conflicts and their resolution, and flag unreadable or
ambiguous guidance as a limitation.

The shell installer replaces the entire existing `review-code` skill directory,
including its bundled general files and any custom files within it. Use the
guided per-file consent and customization safeguards above for a manual update.

An existing
`~/.config/opencode/review-code/specialists/.migration-<specialist>.pending`
from an earlier unshipped version is unresolved. For the guided route, preserve
the journal, destination and remaining sources; do not inspect or change the
journal. Stop and seek authorized manual reconciliation before proceeding. The
shell installer does not check for or block on journals. Effective reads and
live discovery are not established merely by copying; report them as
unverified if not checked.

After copying, confirm that each installed skill directory contains its
`SKILL.md` and that its relative links and supporting-file links resolve at
the expected locations, including Forge's link to the sibling `grilling`
directory. Report each skill discovered, the files copied, and any overwrite
or deletion that was approved, skipped, or left incomplete.

The bundled `grilling` skill is adapted from
[`skills/productivity/grilling/SKILL.md`](https://github.com/mattpocock/skills/blob/dc4eb4d7e5e8c7a6720fb10d7823984ad11b49bf/skills/productivity/grilling/SKILL.md)
at commit `dc4eb4d7e5e8c7a6720fb10d7823984ad11b49bf`, with a local rule for
routing operational blockers. Its MIT notice is included in
`skills/grilling/LICENSE`.

## 4. Merge the configuration

Read the repository's `opencode.template.json` for the setup's intended
settings, then check support and precedence in the target OpenCode V2 version:

```json
{
  "default_agent": "main",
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

Check applicable configuration layers for overrides affecting `default_agent`,
`main`, `orchestro`, and the four professional roles, including disabled
definitions, different models, or permission changes. Report conflicting
settings with sensitive context redacted. Do not silently change or remove
agent entries, including legacy entries. If a conflict blocks the requested
setup and consent to fix it is refused or unavailable, leave it intact and
report the limitation.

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

Invoke Forge explicitly with `forge` or `forge <prompt>`. An incidental mention
or a general request for coordinated work does not trigger it.
[`skills/forge/SKILL.md`](skills/forge/SKILL.md) directs the invoking agent to
interpret [`ForgeReviewPolicy.tla`](skills/forge/ForgeReviewPolicy.tla) as the
authoritative workflow. The model does not execute or enforce itself.
`ForgeReviewPolicy.cfg` is a model-checking example, not a runtime prerequisite.
The old `dispatch-requirements.md` is copied with the skill directory but is
not referenced by the current skill and describes the former worker roles.

- **Intent:** Use `grilling` through the invoking agent to clarify the goal,
  rationale, constraints, and success criteria. Summarize the interview and any
  open issues for that agent to decide next steps. Only that agent contacts the
  user when needed. Normal interview questions still call for user input, and
  Forge cannot move past intent until the user explicitly confirms shared
  understanding and any other applicable gate is met. Do not infer consent or
  ask for a second confirmation when the requirements are already satisfied.
  This is not a prerequisite for independently authorized work outside Forge.
- **Findings and planning:** A `software-architect` prepares findings; a
  separate architect dispatch reviews them before planning advances. A
  `software-architect` prepares the plan and its actionable execution plans for
  separate architect review. Give workers the actual context, relevant
  artifacts and versions, scope, and checks; skill and conversation context
  are not inherited.
- **Implementation and integration review:** `software-engineer` workers carry
  out reviewed tasks once their dependencies are satisfied. Concurrent work
  requires distinct workers and disjoint whole-path ownership, including
  generated outputs and non-file artifacts by locator. Serialize work with
  shared outputs or dependencies. Integration review is by a separate
  engineer who did not implement the work; approval completes the workflow.
  Return material issues to the responsible authors for meaningful corrections
  before fresh independent review. Neither product management nor SDET is a
  worker role in this model.

If the policy or a required skill, worker, or correction is unavailable,
stop affected work and report the blocker. Route operational blockers and
escalation decisions to the invoking agent, not directly to the user. If that
agent is already running the skill itself, it makes the decision directly
without self-dispatch. A workflow review is not user authorization to publish
or act outside scope. Continue using evidence-based debugging, root-cause
analysis, appropriate test-first work, regression tests, and verification
before completion claims.

No Superpowers installation, version check, release lookup, or update is required
for this native setup. It is not equivalent to every Superpowers capability.
If a specifically authorized migration removes the Superpowers plugin
registration, an existing cached Superpowers installation and its skills may
become unavailable; cached files are not deleted.

The global configuration may contain unrelated plugins. Preserve all unrelated
plugin entries, comments, and configuration; only remove a specifically approved
Superpowers registration when that is the requested change. Never assume a
configured plugin is loaded or that a cache is deleted.

## 6. Verify and report

1. **File checks:** Compare the installed files with the intended source,
   accounting for preserved customizations. Check skill support files and
   relative links. For repository verification without touching the real
   OpenCode installation, `sh tests/install-test.sh` uses a temporary home
   and largely synthetic fixtures (one case uses macOS-style `stat`). It
   checks file-copy and replacement behavior and confirms the script leaves
   configuration untouched. It does not check live discovery or dispatch.
2. **Discovery checks:** If needed, use the target version's supported reload
   command (such as `/reload`) with consent; the installer does not do it.
   Check the effective configuration for the intended project, not just the
   edited file. If supported and non-mutating, inspect `opencode debug config`
   privately and run `opencode debug agents`. Look for `main`, `orchestro`,
   `product-manager`, `software-architect`, `software-engineer`, and
   `sdet-quality-assurance`, the default `main`, and depth 2 where supported.
   An existing session can retain its selected agent. Check models and
   permissions against the intended definitions.
   Use the native skill tool to check which copied skills are actually
   discoverable, including Forge and grilling; record the names it exposes.
   Note any legacy agents or skills still discoverable. Report only non-secret
   settings and redacted conflicts, not raw debug output.
3. **Optional runtime smoke checks:** Only with authorization and in a safe
   test project, try a bounded, read-only dispatch, such as asking `main`
   to delegate to `orchestro` to have `software-architect` summarize a test
   `README.md` without changing files. Check whether the requested agents and
   models were actually used and the relevant task context arrived. Test other
   roles or skills separately if needed. Testing Forge's intent gate with
   `forge <bounded test prompt>` is not a test of independent review,
   ownership, or integration dispatch. Do not authorize file changes or
   publication via a discovery smoke check.

File copying, listings, and configuration checks do not establish successful
model invocation, skill loading, effective preference reads, or a working
Forge dispatch. `tests/forge-workflow-test.sh` still asserts parts of the
former workflow and is not evidence that the new workflow works in OpenCode.
Report unsupported or untested behavior, including the `review-code` worker
gap, rather than assuming that a retained legacy file or a new professional
role resolves it.

Report each check and its actual result, copied/skipped files, approved
conflicts, the established OpenCode version and any update recommendations
actually assessed, missing dependencies, overrides, failures, and anything
unsupported or untested. No Superpowers release recommendation is implied when
no release check was performed. A configured plugin is not proof it loaded;
model listing is not proof of access. Do not claim universal compatibility or
successful verification where not tested.

References: [configuration](https://opencode.ai/docs/config/),
[agents](https://opencode.ai/docs/agents), [models](https://opencode.ai/docs/models),
[CLI](https://opencode.ai/docs/cli),
[plugins](https://opencode.ai/docs/build/plugins),
[skills](https://opencode.ai/docs/skills), and
[Superpowers OpenCode guide](https://github.com/obra/superpowers/blob/main/docs/README.opencode.md).
