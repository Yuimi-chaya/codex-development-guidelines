# One project, one recovery entry point

Use the project's language and headings. Preserve existing history when adopting this structure. No empty sections are required.

## Project model

Explain the project's purpose and a few choices worth preserving. Keep design intent distinct from observed behavior. Point to a contract, decision, test or accepted example where useful.

Map common work to entry points, editable sources, generated outputs and verification. When a route changes, replace the stale route at the top. Keep a useful former name in the log so searches still find the transition. Do the same for outdated assumptions about ownership, architecture or verification.

For unfinished work, add a short current status near its route or in a small opening block. Give the affected branch or version, last verified result and next useful step. Remove resolved items from current status. Do not promote one checkout's local state to a project-wide fact.

## Preferences and major incidents

- **Preferences:** keep confirmed project-wide choices and recurring choices supported by evidence of user intent. Include scope and a safe source. Replace superseded preferences. One-off instructions stay local.
- **Major incidents:** record verified high-impact events such as lost data or a broken installation. Include actual impact, trigger, evidence, prevention and recovery check. Leave unknown causes open. Ordinary bugs belong in the log.

## Searchable history

One short entry per durable outcome. Prefer concrete names a future search will find. Follow the established format or use:

`time with zone | thread | result | files @ checkpoint | context, rationale and evidence`

Keep the context brief. For example, “Rewriting main automatically closed four reviewed PRs. We resubmitted them as three because two patches changed the same version field and combining them avoided a merge conflict.”

- Use an actual timestamp and a shareable thread ID or established alias. Use `unavailable` or `withheld` when needed. Label reconstructed history.
- For a verified commit use its ID. For a note staged with its code, use `same commit` (本次提交) as a relative reference. Locate the introducing commit with Git history. If changes remain separate or uncommitted, record the actual base and pending state. Never invent a checkpoint.
- A discovery alone can matter. Record the observed version and use `no code change` if useful. Link later corrections to the earlier claim. Only revisit rejected approaches when their premises warrant it.
- Preserve the key causal link and the evidence that distinguishes it from other explanations. Mention checks or open gates only where they affect the next decision. Keep test results tied to their version and distinguish local checks, CI, acceptance, merge and release.

## Example

Fictional project, identifiers and events. The opening reflects the latest verified state. The log retains the old route for search.

```markdown
# 读者站开发笔记

## 项目模型
- 图片预览只写入 preview/，原图保持不变。依据见 docs/images.md。
- 预览入口 src/preview.ts，输出路径由 src/paths.ts 决定。用 tests/preview.spec.ts 验证。
- 当前进度（main @ c82e104）：本地回归通过，待 Windows CI 核对路径大小写。

## 项目偏好
- 文章页布局由用户确认视觉效果，自动化测试覆盖交互。见 docs/reading.md。

## 变更日志
- 2026-12-10T09:10:00+08:00 | T17 | 修复预览串目录 | src/paths.ts @ 本次提交 | 缓存键漏掉输出目录，切换目录后仍命中旧路径。补全键后原场景通过。
- 2026-12-12T15:12:00+08:00 | unavailable | 修正笔记中的预览入口 | main @ c82e104，无代码改动 | CLI 已从 src/images.ts 转到 src/preview.ts，已沿调用链核对。
```

## Coordination

If two writers started from the same revision, apply only the missing delta to the latest copy. Reconcile overlapping claims against the relevant revision. Preserve both writers' independent additions and verify the result once. If ownership or a conflict remains unresolved, return the pending edit to the owner. Rereading alone cannot serialize writers.

Identical paths in different worktrees can diverge. Exchange changes through the project's established merge or handoff process. Never assume a local edit reached other copies.
