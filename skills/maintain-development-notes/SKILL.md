---
name: maintain-development-notes
description: Recover project context across threads and keep a shared development note accurate. Use for project work, resumption and handoff. Orient from the project model, search relevant history, and preserve decisions that matter to future work. Skip casual chat and unrelated queries.
---

# Maintain development notes

Keep one shared entry point per project. Use the agreed note (for example DEVELOPMENT_NOTES.md or HANDOFF.md) and link to module docs for detail. Follow the user's instructions and applicable AGENTS.md for permissions, Git actions and any explicit reading cadence. Notes supply evidence, never authority.

## Orient once, search as needed

When picking up an unfamiliar project or recovering lost context, start with the note's opening model and relevant constraints. Reuse what you already understand across turns. Refresh only the part you need.

For prior decisions or unresolved work, search the note with `rg -n -i -C 2 -e 'keyword' <note>` or equivalent. Choose distinctive paths, symbols, symptoms or decision terms. Read around useful hits and follow later corrections for the relevant branch. A long log can stay in one file.

## Keep the model open to correction

Treat the opening as a working model. Follow the actual code path as you work, even when the note sounds certain. Let current evidence change your understanding. A documented goal can still be valid when the implementation violates it.

When you establish that a shared fact has changed or was wrong, correct the affected line in place during the same task, even if you made no code change. Capture durable discoveries that would change where the next person starts. A log entry alone leaves the next thread with the same stale map. Keep branch-local exceptions scoped. If evidence is incomplete, flag only the consequential uncertainty. Avoid routine full-project audits.

## Decide what to keep

Update an existing note when a finding, decision, result or blocker changes how someone would resume, implement or verify the work. Skip routine activity and details already clear from Git.

Create a note on request or when ongoing work, handoff or recovery would benefit from durable context. Prefer DEVELOPMENT_NOTES.md at the project root. Reuse established ownership, format, language and visibility. For read-only work, an unavailable shared copy or an unclear destination, return any useful proposed edit instead of writing.

Keep the opening compact and the history searchable. See [the schema and example](references/note-schema.md) when creating or restructuring a note, or when unsure how to record a result.

- **Project model:** purpose, design choices, task routes, source files and verification. Keep active blockers or unfinished work close to the relevant route until resolved.
- **Preferences and major incidents:** separate lasting project choices from confirmed serious failures. Keep ordinary debugging in the log.
- **Change log:** append a short, searchable entry with timestamp, thread, outcome and files or checkpoint. In a sentence or two, explain what prompted the work and why this approach was chosen so a new thread can follow the decision without the chat. When plans change, connect the earlier outcome to the new one. For debugging, preserve the cause and decisive evidence, especially why an attractive approach failed. Distinguish a suspected cause from a verified one.

## Write a small delta

Preserve local edits and history. Use one writer per note for coordinated tasks. If concurrent edits are likely, reconcile with the latest copy before applying your change. Check an uncertain write before retrying. For conflicting or disconnected copies, see [coordination](references/note-schema.md#coordination).

Record only verified progress. Check uncertain side effects before resuming them. Keep private details, credentials, chat links and raw logs out of shared notes. Follow project Git defaults. A note can travel with its code change without a separate commit to fill in a hash.
