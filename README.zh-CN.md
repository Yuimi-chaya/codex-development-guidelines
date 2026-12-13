# 给 Codex 配一份适合你的 AGENTS.md

[English](README.md) · [设计取舍与案例](docs/design.zh-CN.md) · [维护指南](CONTRIBUTING.md)

你可能希望 Codex 修完一个问题就本地提交，团队却要求所有修改留在工作区等人审。这里提供两项可独立使用的 Skill，分别帮你把工作习惯写进已有指令，以及让新线程从项目笔记接手工作。

## 先试一次只读预览

下载并解压仓库，或用 Git 获取副本。在 Codex 中打开仓库目录。

```sh
git clone https://github.com/Yuimi-chaya/codex-development-guidelines.git
```

把下面这段发给 Codex。预览无需安装 Skill 或运行维护脚本。

> 阅读 skills/adopt-agent-policy/SKILL.md，帮我预览用户级 AGENTS.md 的合并方案。只读，保留已有偏好和当前模型。告诉我实际生效的文件、建议改动的差异和原因，先别写文件。

先看目标路径。默认检查 `CODEX_HOME` 下的 `AGENTS.md`，未设置时通常在 `~/.codex`。同一层的 `AGENTS.override.md` 可能优先生效。只想改一个项目时，直接指定那个项目的根目录，别把这份指南仓库当成目标项目。

确认方案后，可以这样授权写入。

> 只把刚才确认的差异合入目标文件，保留原文件备份，告诉我恢复方法。不要改模型设置或安装其他工具。

在目标项目开一个新线程，让 Codex 说明对一次小修会怎样验证、是否提交，检查回答是否符合你的选择。

## 合并后会有什么变化

假设你已经写了“用中文，提交前跑测试”，又明确允许本地提交、禁止推送。合并后的相关片段可以是：

```markdown
## 交付
- 用中文说明改动和验证结果。
- 运行项目要求的测试。通过后只提交本任务的改动，保留无关修改和暂存状态。
- 不推送。测试受阻时留下工作区差异并说明原因。
```

若团队要求人工提交，保留该约定。也可以只调整一条偏好，例如“新项目适合 Git 时默认初始化，验证后只做本地提交，仓库外备份不适合提交的改动”。当前使用的 Shell、机器性能或可选模型也只作为建议依据。只有在你需要选择模型时，才有必要核对候选能力与费用。

## 只用你需要的部分

| 目标 | 入口 |
|---|---|
| 自己挑几条规则 | [中文运行底稿](skills/adopt-agent-policy/assets/runtime-policy.zh-CN.md)，可直接阅读、改写 |
| 建立或更新个人配置 | [adopt-agent-policy](skills/adopt-agent-policy/SKILL.md) · [升级已有配置](workflows/UPDATE.md) |
| 让新线程接手项目 | [maintain-development-notes](skills/maintain-development-notes/SKILL.md) · [笔记示例](skills/maintain-development-notes/references/note-schema.md) |
| 了解委派、媒体、恢复和正文写作的取舍 | [设计案例](docs/design.zh-CN.md) · [规则目录](references/rule-catalog.md) |

要长期使用，可让 Codex 从选定版本安装对应的完整 Skill 目录，包含其子目录。只安装 Skill 时不会同时要求改写全局指令。更新时先比较当前配置，保留本地决定。

## 接手一个老项目

在目标项目里，安装笔记 Skill 后可以这样用：

> 用 $maintain-development-notes 接手导出模块。先看已有交接记录，再核对当前入口。查查上次为什么放弃缓存方案。允许修正过时的笔记，先别改代码。

新线程先读项目地图，再按符号、路径或症状查历史。发现入口换了就修正地图。如果代码违反了仍然有效的设计约定，记录缺陷并保留约定。已有 `HANDOFF.md` 可以继续用，多个工作树通过项目已有的协作方式汇合变更。

[旧版 Windows 个人示例](examples/README.md)展示了更严格的自定义偏好。[行为场景](tests/policy-scenarios.md)可用于审阅规则在具体任务中的表现。

[更新记录](CHANGELOG.md) · [MIT 许可](LICENSE)
