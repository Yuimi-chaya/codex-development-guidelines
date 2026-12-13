# Maintaining the guidelines

Start with a real task where the current guidance fails. Explain the failure, who it affects and what the new rule costs on an ordinary task. Prefer revising an existing principle over adding a special case. Keep machine-specific settings in examples.

## Where changes belong

- Runtime behavior lives in [English](reference/AGENTS.md) and [Chinese](reference/AGENTS.zh-CN.md). Keep their intent aligned. The [catalog](references/rule-catalog.md) connects stable IDs to the rationale in the modules. Keep IDs out of installed instructions.
- Configuration logic belongs in [adopt-agent-policy](skills/adopt-agent-policy/SKILL.md). The [notes Skill](skills/maintain-development-notes/SKILL.md) can be installed separately. Keep relative links inside each package.
- User-facing examples belong in both READMEs or the longer [design discussion](docs/design.md). Existing examples under examples/ illustrate an individual setup.

## Check a checkout

Maintenance uses Python 3.10+ and PyYAML. In your preferred Python environment at the repository root run:

```sh
python -m pip install -r scripts/requirements.txt
python scripts/policy.py
```

After changing the tagged sources, run `python scripts/policy.py --write` to regenerate both assets. Review the diff, then rerun the read-only check. This replaces the previous PowerShell sync, validation and regression commands. No scripts run during normal Skill use.

The check compares IDs and generated text, parses package metadata, and follows local inline Markdown file links. It does not validate external URLs, anchor names, translation quality or model behavior.

## Check a behavior

Choose a relevant [scenario](tests/policy-scenarios.md). For an independent run, give the evaluator only the [inputs](tests/adoption-forward-cases.md) and applicable Skill files. For reader tests, keep [review notes](tests/artifact-reading-cases.md) separate from the excerpt. Compare the old and new versions on the same task with the same model, permissions and inputs. Record the revision, environment, observed actions, extra questions, repeated reads and deviations. Label a manual walkthrough as such.

For configuration changes, preview twice against a disposable target with existing rules. Look for unrelated rewrites, duplicate rules or a changed effective path. Do not test against a contributor's live home. In a PR describe the reason, affected behavior, checks performed and remaining limits.
