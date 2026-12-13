# Codex development guidelines

[简体中文](README.zh-CN.md) · [Design decisions](docs/design.md) · [Contributing](CONTRIBUTING.md)

Your personal projects might welcome local commits after tests pass. Your team might want every change left for review. Use one Skill to merge working preferences into an existing `AGENTS.md`, and another to help a fresh thread pick up a project. Either works on its own.

## Preview a change without writing files

Download and extract this repository or clone it, then open that directory in Codex.

```sh
git clone https://github.com/Yuimi-chaya/codex-development-guidelines.git
```

Send this prompt. No Skill installation or maintenance scripts are needed for the preview.

> Read skills/adopt-agent-policy/SKILL.md and preview a merge into my user-level AGENTS.md. Keep my preferences and current model. Show the effective file path, proposed diff and reasons. Stay read-only.

Check the path first. By default the Skill looks under `CODEX_HOME`, usually `~/.codex` when unset. An `AGENTS.override.md` at the same level can take precedence. For a project-only change, specify the intended project root explicitly so this checkout is not mistaken for your project.

Once the diff looks right, you can approve the scoped change.

> Apply only the agreed diff to that file. Back up the original and explain how to restore it. Leave model settings and installed tools alone.

Open a fresh thread in your target project. Ask how it would verify a small fix and whether it would commit. Check the answer against your choices.

## What a merge looks like

Suppose your current instructions say “Answer in English and test before committing.” You allow local commits and prohibit pushes. A merged excerpt might read:

```markdown
## Delivery
- Summarize changes and verification in English.
- Run the required tests. On success, commit only this task's changes and preserve unrelated edits and staging.
- Do not push. If testing is blocked, leave the diff for review and explain why.
```

Keep manual commits if your team requires them. For solo work you could instead request “Initialize Git in suitable new projects, commit verified changes locally and back up non-committable edits outside the repository.” The detected shell, hardware and available models inform recommendations. Research candidate capabilities and costs when a model choice is actually open.

## Pick what you need

| Goal | Start here |
|---|---|
| Borrow a few rules | [Editable English baseline](skills/adopt-agent-policy/assets/runtime-policy.en.md) |
| Configure or update instructions | [adopt-agent-policy](skills/adopt-agent-policy/SKILL.md) · [Update workflow](workflows/UPDATE.md) |
| Resume across threads | [maintain-development-notes](skills/maintain-development-notes/SKILL.md) · [Worked note](skills/maintain-development-notes/references/note-schema.md) |
| Understand delegation, media, recovery and writing choices | [Design examples](docs/design.md) · [Rule catalog](references/rule-catalog.md) |

For repeated use, ask Codex to install the complete chosen Skill directory, including its subfolders, from a specific revision. Installing a Skill alone leaves your global instructions alone. Compare local decisions before updating.

## Resume an older project

After installing the notes Skill, try this in the target project:

> Use $maintain-development-notes to pick up the export module. Check the existing handoff against the current entry point. Find why caching was rejected. You may correct outdated notes. Leave code unchanged.

Start with the project map and search by symbol, path or symptom. If the entry point moved, correct the map. If code violates a current contract, keep the contract and document the defect. Reuse an existing `HANDOFF.md`. Reconcile separate worktrees through the project's usual collaboration process.

The [historical Windows example](examples/README.md) illustrates stricter individual preferences. Explore [behavior scenarios](tests/policy-scenarios.md) to see the choices in context.

[Changelog](CHANGELOG.md) · [MIT license](LICENSE)
