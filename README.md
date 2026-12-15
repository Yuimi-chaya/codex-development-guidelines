# Agent Harness 条件规则：Lean 4 形式化

这是 [Codex 开发准则](https://github.com/Yuimi-chaya/codex-development-guidelines/tree/main) 的独立研究分支。它研究一个配置问题：把始终生效的规则改成按条件触发后，哪些原先被拦住的行动会获得许可？

例如，项目允许本地工作，禁止发布，且运行逻辑的改动必须跑完整测试。[示例](Harness/Example.lean)证明，纯文案改动可以只跑针对性测试。若把运行逻辑误判成文案，验证器会指出违规方案 `focused`。发布权限由基础约束控制，两种分类下都禁止发布。

证明的适用范围取决于模型中的候选行动、触发条件和安全规范。实际使用时，还需要检查任务分类是否准确、候选是否齐全，以及执行时授权是否仍然有效。

**在规则内容和基础可行性不变时，条件化只会增加可选方案。但真正的安全判据不是「每条规则各自没问题」，而是「每个不安全候选仍被至少一条活跃规则挡住」。** 两次独立看来安全的放宽，合在一起可以不安全。

[研究报告](RESEARCH.md) · [实编记录](evidence/verification.txt) · [公理审计源码](Audit.lean)

## 复现

在研究分支的根目录执行下列命令。向 `research/formal-verification` 推送或提交以它为目标的 PR 时，[GitHub Actions](.github/workflows/verify.yml) 会运行完整审计。随附的实编记录对应原始 Linux 快照，每次 CI 的结果见当次运行日志。

安装 [Lean 官方推荐的 Elan](https://lean-lang.org/install/)，解压后进入本目录。Elan 会读取 `lean-toolchain` 并选择 [Lean **4.36.0**](https://github.com/leanprover/lean4/releases/tag/v4.36.0)。本项目只用该发行版自带的 Lean、Lake 和 `Std`，没有 Mathlib 或额外 Lean 依赖；`lake-manifest.json` 的依赖列表为空。首次获取工具链需要网络，之后编译项目源码不需下载依赖。

```text
lean --version
lake build
lake env lean -DwarningAsError=true Audit.lean
```

如要从项目干净重编译、逐模块把警告视为错误、核对全部定理的依赖及源文件哈希，另需 Python 3.9+，运行：

```text
python3 scripts/verify.py
```

Windows 可使用 `py -3 scripts/verify.py`（需将 Lean/Lake 加入 PATH）。本包已在 Linux x86-64 从干净项目编译成功；89 条定理逐条执行 `#print axioms`，42 条零公理依赖，其余只使用 Lean 标准的 `propext`、`Classical.choice`、`Quot.sound` 的子集。未运行 Windows 实机。本脚本会清除当前 Lean 项目的 Lake 构建产物，不改源码。验收不使用模型判断，也不运行真实 Agent 任务。

## 从哪里读

| 想查什么 | Lean 模块 |
|---|---|
| 加一条规则、何时严格缩小或为空、条件化的精确增量 | `Harness/Space.lean` |
| 单条、两两兼容反例、冗余、有限/无限冲突核 | `Harness/Conflict.lean` |
| 新增部分何时安全、误报漏报、联合放宽、单点漏触发容错 | `Harness/Safety.lean` |
| 只看见部分状态时的最保守必要激活与不可能性 | `Harness/Observation.lean` |
| 单条规则允许严格且安全放宽的充要条件；仅凭观测值时的最宽安全策略 | `Harness/Synthesis.lean` |
| 多步执行、不变式与失效授权实例 | `Harness/Trace.lean` |
| 有限候选扫描的正确性、枚举缺项的反例 | `Harness/Finite.lean` |
| 可运行的本地校验/发布权限分离示例 | `Harness/Example.lean` |

`Harness.lean` 导入完整项目。反例都作为可编译的反命题或具体见证保存；没有把预期证明失败的代码混进默认构建。
