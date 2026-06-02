# ship 🥷

> **从 0 到上线的全流程编排器** —— 一句话触发，把一个模糊的想法带到生产环境，再留下一份自描述的项目。

[![phases](https://img.shields.io/badge/phases-6-blue)](#phase-流程)
[![state](https://img.shields.io/badge/state-.ship--state.json-orange)](#状态机)
[![tools](https://img.shields.io/badge/tools%20sensor-detect--tools.sh-green)](#工具检测)

`ship` 是一个 Claude skill，把一个产品想法从需求走到上线的 6 个阶段串成一个**可暂停、可恢复、可审计**的工作流。它不重复造已有 skill 的轮子（`think` / `design` / `check` / `hunt` 等），而是**编排**它们。

## 它能做什么

打开 Claude，在任何项目目录里输入 `/ship`，会得到：

1. **自动感知** —— 跑工具检测，看 Figma / GitHub / Linear / Docker / Playwright 等哪些 MCP/CLI 可用，挑出最快的路径
2. **状态恢复** —— 读 `.ship-state.json`，告诉你"项目在第 3 阶段，上次卡在……"
3. **6 阶段流水线** —— 依次走完，每一步都产出可签字的产物
4. **显式门禁** —— 每阶段结束前必须由你 sign-off，不会自动推进
5. **可重入** —— 中途关掉对话再开，跑 `/ship` 会从上次的地方继续
6. **可审计** —— 所有决策（"砍了 v1 的多语言"）、所有风险（"用的是 SQLite，单机"）都写进 state，再开 ship 看得到

## 6 个阶段

| #   | 阶段             | 主要产物                   | 关键问题                                       |
| --- | ---------------- | -------------------------- | ---------------------------------------------- |
| 1   | **Requirements** | `prd.md`                   | 谁痛、痛在哪、成功的标准是什么                 |
| 2   | **Design**       | `design-spec.md` + `.pen`  | Token 定了吗？空状态/错误状态画了吗？          |
| 3   | **Build**        | `architecture.md` + PR URL | 架构 doc 和代码是同 PR 吗？类型检查过吗？      |
| 4   | **Test**         | `test-report.md`           | 单元 + e2e + 视觉 + API 都过吗？有 waiver 吗？ |
| 5   | **Deploy**       | deploy URL + monitor URL   | 回滚**真的**练过一次吗？监控是有人看的吗？     |
| 6   | **Wrap-up**      | `README.md` + `Makefile`   | 下一个人打开项目，5 分钟能上手吗？             |

每阶段的详细 playbook 在 `references/0X-*.md`。

> Phase 6 是 ship 闭环的关键一步：它读 prd / architecture / state，渲染一份**目标项目**的 README 和 Makefile。下一个接手的人 `make help` 就能看到所有命令，看 5 分钟 README 就能跑起来。

## 快速开始

### 通过 npx skills 安装（推荐）

```bash
# 装到所有 agent（claude-code / codex / opencode 等）
npx skills add G-Will/ship

# 只装到 Claude Code
npx skills add G-Will/ship -a claude-code
```

这是 [vercel-labs/skills](https://github.com/vercel-labs/skills) 的标准安装方式。安装完会自动：

- 把 ship 软链到 `~/.claude/skills/ship`（或对应 agent 的 skills 目录）
- 以后用 `npx skills update ship` 拉最新

### 通过软链安装（开发用）

如果你想直接改 ship 源码并实时生效：

```bash
# 软链到 agents skills 目录
ln -sfn /Users/will/projects/ship /Users/will/.agents/skills/ship

# 软链到 claude skills 目录
ln -sfn ../../.agents/skills/ship /Users/will/.claude/skills/ship
```

项目移动到别处后，重新软链一次即可（`-f` 覆盖旧软链，内容跟着项目走）。

### 卸载

```bash
# npx skills 装的
npx skills remove ship

# 软链装的
rm /Users/will/.agents/skills/ship /Users/will/.claude/skills/ship
```

### 使用

进入你想做的项目目录，输入：

```
/ship
```

ship 会：

1. 跑 `bash scripts/detect-tools.sh`，报告可用的 MCP / CLI
2. 读 `.ship-state.json`（不存在就建一个空 state，phase 0）
3. 打印 5 行进度，问"做什么 / 继续 / 跳到 / 暂停"
4. 按你的选择读对应的 `references/0X-*.md`，开干

## 状态机

`.ship-state.json` 是 ship 的"长期记忆"。每次进入 ship 都会重新跑工具检测（**不信任缓存**），然后按 state 决定从哪继续。

```json
{
  "schema_version": 1,
  "project": { "name": "...", "stack": ["nextjs", "prisma"], "type": "web" },
  "phase": 3,
  "phase_name": "build",
  "available_tools": { "mcps": { "figma": true, "github": true, ... }, "clis": { ... } },
  "paths_taken": { "requirements": "linear", "design": "figma-mcp", ... },
  "artifacts": {
    "prd.md":          { "status": "approved", "path": "prd.md" },
    "design-spec.md":  { "status": "approved", "path": "design-spec.md" },
    "architecture.md": { "status": "draft",    "path": "architecture.md" },
    "pr_url":          { "status": "missing" },
    "test-report.md":  { "status": "missing" },
    "deploy_url":      { "status": "missing" },
    "README.md":       { "status": "missing" },
    "Makefile":        { "status": "missing" }
  },
  "decisions": [ { "id": "D1", "phase": 1, "decision": "...", "rationale": "..." } ],
  "risks":     [ { "id": "R1", "phase": 2, "description": "...", "mitigation": "..." } ],
  "gaps":      [ "Linear MCP absent — issues tracked in prd.md" ]
}
```

完整 schema 见 [`references/state-template.md`](./references/state-template.md)。

`decisions` 和 `risks` 是**append-only**的——ship 不删历史，这是项目的记忆。

## 目录结构

```
ship/
├── SKILL.md                          ← skill 入口（Claude 读这一份决定怎么跑）
├── README.md                         ← 本文件
├── scripts/
│   └── detect-tools.sh               ← 工具检测传感器（每次进 ship 都跑）
└── references/
    ├── tools-matrix.md               ← MCP/CLI 可用性 + fallback 表
    ├── state-template.md             ← .ship-state.json 完整 schema
    ├── stack-presets.md              ← phase 6 用，按栈填 Makefile 默认命令
    ├── 01-requirements.md            ← phase 1 playbook
    ├── 02-design.md                  ← phase 2 playbook
    ├── 03-build.md                   ← phase 3 playbook
    ├── 04-test.md                    ← phase 4 playbook
    ├── 05-deploy.md                  ← phase 5 playbook
    ├── 06-wrap-up.md                 ← phase 6 playbook（生成 README + Makefile）
    └── templates/
        ├── README.template.md        ← 目标项目 README 模板
        └── Makefile.template         ← 目标项目 Makefile 模板
```

## 它和别的 skill 怎么分工

ship 是个**编排器**，不是单点工具。它不重复造轮子，而是调度：

| 你想做            | 直接用     | ship 内部怎么调                          |
| ----------------- | ---------- | ---------------------------------------- |
| 出方案 / 评估方案 | `think`    | phase 1 开头用 think 框定问题            |
| 做页面 / 改样式   | `design`   | phase 2 用 design 出视觉                 |
| 看代码 / 合并前   | `check`    | phase 3 末尾、phase 5 release 后用 check |
| 排查 / 报错       | `hunt`     | phase 4 红了之后用 hunt 找根因           |
| 研究 / 深入学习   | `learn`    | phase 1 用 learn 调研同类产品            |
| 长文档 / runbook  | `kami`     | phase 3 用 kami 写 architecture.md       |
| 改稿 / 去 AI 味   | `write`    | phase 1 末尾用 write 润色 PRD            |
| 简化代码          | `simplify` | phase 3 build 完用 simplify 收尾         |

如果你只需要单点能力（比如只要 review），直接调对应的 skill 就行。**ship 是给"从 0 到 1"的多阶段工作流的。**

## 设计原则

1. **每个门禁都要你签字**。ship 永远不会自动推进阶段。跳过门禁 = 在 `decisions[]` 里写一条"我跳过了 X，理由是 Y"。
2. **小 commit，大 PR**。phase 3 不允许"加 screen + 写测试 + 改 deploy 配置"塞一个 commit。`git revert <sha>` 应该能干净地回滚。
3. **文档和代码同 PR**。phase 3 强制 `architecture.md` 和代码同 PR。phase 6 强制 README 跟最新代码。
4. **回滚必须练过**。phase 5 的"完成"条件不是 deploy URL 返 200，而是**真的在当前环境里回滚过一次**。
5. **不静默 fallback**。如果 Figma MCP 没有而你需要它，ship 会问你"装 / 降级到 markdown / 取消"，不会偷偷换路径。
6. **状态文件永不删**。`ship` 一轮走完 `.ship-state.json` 留着——它是这个版本的发布记录。

## 反模式（ship 会拦你）

- ❌ "Just code it"——没有 PRD 就开始 build
- ❌ 一个 mega-commit 把几个阶段的事混一起
- ❌ `architecture.md` 和代码不同步
- ❌ "测试过了"——没有视觉回归和 API 回归
- ❌ 部署完没真回滚过
- ❌ 缺工具时 ship 默默换降级方案
- ❌ 项目小就跳过 phase 6——50 行的脚本也要 README + Makefile

详见 [`SKILL.md § Anti-patterns`](./SKILL.md)。

## 贡献 / 修改

要加新阶段：

1. 在 `references/0N-*.md` 写 playbook（gate / 产物 / 反模式）
2. 更新 `SKILL.md` 的 phase index 表
3. 更新 `references/state-template.md` 加对应 artifact 字段
4. 在 `references/tools-matrix.md` 写依赖的工具

要加新栈预设（影响 phase 6 生成的 Makefile 默认命令）：

1. 在 `references/stack-presets.md` 加一段
2. 命名用小写 slug（和 `state.project.stack` 里写的一致）
3. 11 个命令变量必须填全，缺哪个就 `TODO: 手填`

要改 README / Makefile 模板：

直接编辑 `references/templates/*.template`——但要通知所有跑过 ship 的项目"重新 wrap 一次"，否则文档会漂移。

## 许可

本 skill 跟随你所在团队/项目的许可证。
