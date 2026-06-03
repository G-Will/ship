# ship 🥷

> **从 0 到上线的全流程编排器** —— 一句话触发，把一个模糊的想法带到生产环境，再留下一份自描述的项目。

[![phases](https://img.shields.io/badge/phases-6-blue)](#阶段)
[![state](https://img.shields.io/badge/state-.ship--state.json-orange)](#状态机)
[![tools](https://img.shields.io/badge/tools%20sensor-detect--tools.sh-green)](#工具检测)
[![agents](https://img.shields.io/badge/agents-claude%20code%20%7C%20codex%20%7C%20opencode-purple)](#安装)
[![license](https://img.shields.io/badge/license-MIT-lightgrey)](#许可)

`ship` 是一个 **agent skill**，把一个产品想法从需求走到上线的 6 个阶段串成一个**可暂停、可恢复、可审计**的工作流。它不重复造已有 skill 的轮子（`think` / `design` / `check` / `hunt` 等），而是**编排**它们。

它面向任何支持 skills 协议的 agent——Claude Code、Codex、OpenCode、以及兼容 [vercel-labs/skills](https://github.com/vercel-labs/skills) 规范的运行时。

---

## 目录

- [它能做什么](#它能做什么)
- [什么时候用 / 什么时候不用](#什么时候用--什么时候不用)
- [6 个阶段](#6-个阶段)
- [安装](#安装)
- [使用方法](#使用方法)
- [状态机](#状态机)
- [目录结构](#目录结构)
- [它和别的 skill 怎么分工](#它和别的-skill-怎么分工)
- [设计原则](#设计原则)
- [反模式](#反模式)
- [高级用法](#高级用法)
- [贡献 / 修改](#贡献--修改)
- [FAQ](#faq)
- [许可](#许可)

---

## 它能做什么

在任意项目目录里输入 `/ship`，会得到：

1. **自动感知** —— 跑工具检测，看 Figma / GitHub / Linear / Docker / Playwright 等哪些 MCP/CLI 可用，挑出最快的路径
2. **状态恢复** —— 读 `.ship-state.json`，告诉你"项目在第 3 阶段，上次卡在……"
3. **6 阶段流水线** —— 依次走完，每一步都产出可签字的产物
4. **显式门禁** —— 每阶段结束前必须由你 sign-off，不会自动推进
5. **可重入** —— 中途关掉对话再开，跑 `/ship` 会从上次的地方继续
6. **可审计** —— 所有决策（"砍了 v1 的多语言"）、所有风险（"用的是 SQLite，单机"）都写进 state，再开 ship 看得到
7. **闭环收尾** —— phase 6 自动为目标项目生成 `README.md` + `Makefile`，下一个接手的人 `make help` 就能上手

## 什么时候用 / 什么时候不用

| 适合用 ship                                        | 不适合 ship，直接调单点 skill         |
| -------------------------------------------------- | -------------------------------------- |
| 从 0 到 1 启动一个新产品 / 新模块                  | 只要出一份方案 → `think`               |
| 跨 6 个阶段的全流程：需求 → 设计 → 上线 → 收尾     | 只要做页面 / 改样式 → `design`         |
| 多人协作、需要审计 trail 和 release record         | 只要 review 一次 PR → `check`          |
| 项目会活 6 个月以上，需要可重入和可交接            | 只要排查一次报错 → `hunt`              |
| 工具链会变（今天没 Figma MCP，明天有了）           | 一次性脚本、demo、PoC                  |

**判断标准**：如果你预期这件事会**跨多次会话**、**跨多个阶段**、**会留人接手**，用 ship。如果你只要**一次会话**、**一个动作**、**一次性输出**，直接调对应 skill 更快。

---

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

---

## 安装

### 通过 `npx skills` 安装（推荐）

这是 [vercel-labs/skills](https://github.com/vercel-labs/skills) 的标准安装方式。

```bash
# 装到所有 agent（Claude Code / Codex / OpenCode 等）
npx skills add G-Will/ship

# 只装到指定 agent
npx skills add G-Will/ship -a claude-code
npx skills add G-Will/ship -a codex
npx skills add G-Will/ship -a opencode
```

安装完会自动：

- 把 ship 软链到对应 agent 的 skills 目录（`~/.claude/skills/ship` 等）
- 以后用 `npx skills update ship` 拉最新

### 通过软链安装（开发用）

如果你想直接改 ship 源码并实时生效：

```bash
# 软链到 agents skills 目录（按你用的 agent 选）
ln -sfn /path/to/ship /Users/will/.claude/skills/ship
ln -sfn /path/to/ship /Users/will/.agents/skills/ship
ln -sfn /path/to/ship /Users/will/.codex/skills/ship
```

项目移动到别处后，重新软链一次即可（`-f` 覆盖旧软链，内容跟着项目走）。

### 卸载

```bash
# npx skills 装的
npx skills remove ship

# 软链装的——按你之前装过的目录删
rm /Users/will/.claude/skills/ship
rm /Users/will/.agents/skills/ship
rm /Users/will/.codex/skills/ship
```

### 验证安装

装完之后，进任意项目目录跑：

```bash
ls ~/.claude/skills/ship/SKILL.md   # 或者你的 agent 对应的路径
```

文件存在就 OK。下次在该目录里 `/ship` 就会触发。

---

## 使用方法

### 第一次跑

进你想做的项目目录，输入：

```
/ship
```

ship 会：

1. 跑 `bash scripts/detect-tools.sh`，报告可用的 MCP / CLI
2. 读 `.ship-state.json`（不存在就建一个空 state，phase 0）
3. 打印 5 行进度，问"做什么 / 继续 / 跳到 / 暂停"
4. 按你的选择读对应的 `references/0X-*.md`，开干

### 一个典型 session 的样子

```
你:  /ship
ship: 🥷 ship 已就绪
      ├─ phase: 0 (not-started)
      ├─ tools: figma ✓ github ✓ linear ✗ docker ✓
      ├─ gaps:  ["linear MCP absent — issues will live in prd.md"]
      └─ last:  —

      你是要开始一个新项目，还是这个目录已经有 ship 状态？
你:  开始一个新产品，一个给独立开发者用的发票管理工具
ship: 进入 phase 1 (Requirements)。读取 references/01-requirements.md…
      [给你 5 个问题：目标用户、痛点、关键 metric、scope cut、stack]
      …
      5 分钟后 → 产出 prd.md → gate checklist
ship: phase 1 产物: prd.md ✓
      gate 检查:
        [x] 目标用户明确
        [x] 至少 1 个 success metric
        [ ] 风险列表填了
      ⚠️ 1 项未通过。extend phase 1 / hard-skip / pause?
你:  extend —— 我去补一下风险
      … (几个回合后)
ship: phase 1 sign-off 收到，写入 state。进入 phase 2 (Design)…
```

### 继续 / 跳阶段 / 暂停

ship 在每个 gate 后都会问：

- **continue phase N** —— 把当前 phase 收尾
- **jump to phase N+1** —— 强行跳（会写一条 `decisions[]` 记录）
- **pause** —— 状态留在原地，下次 `/ship` 接着干

### 中断恢复

`/ship` 不会假设"上次说完"——它每次都重新读 `.ship-state.json`，从 `phase` 字段开始。这意味着：

- 关闭对话 → OK
- 切换 agent（Claude Code 切到 Codex）→ OK（state 在项目根）
- 几天后再开 → OK（`last_decided_at` 还在）

---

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

**关键规则：**

- `decisions[]` 和 `risks[]` 是 **append-only** 的——ship 不删历史，这是项目的记忆
- 工具检测**每次**都跑，缓存的 `available_tools` 不可信
- 状态文件**永不删**——一轮走完 `.ship-state.json` 留着，它是这个版本的发布记录

---

## 目录结构

```
ship/
├── SKILL.md                          ← skill 入口（agent 读这一份决定怎么跑）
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

---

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

---

## 设计原则

1. **每个门禁都要你签字**。ship 永远不会自动推进阶段。跳过门禁 = 在 `decisions[]` 里写一条"我跳过了 X，理由是 Y"。
2. **小 commit，大 PR**。phase 3 不允许"加 screen + 写测试 + 改 deploy 配置"塞一个 commit。`git revert <sha>` 应该能干净地回滚。
3. **文档和代码同 PR**。phase 3 强制 `architecture.md` 和代码同 PR。phase 6 强制 README 跟最新代码。
4. **回滚必须练过**。phase 5 的"完成"条件不是 deploy URL 返 200，而是**真的在当前环境里回滚过一次**。
5. **不静默 fallback**。如果 Figma MCP 没有而你需要它，ship 会问你"装 / 降级到 markdown / 取消"，不会偷偷换路径。
6. **状态文件永不删**。`ship` 一轮走完 `.ship-state.json` 留着——它是这个版本的发布记录。
7. **agent 无关**。ship 不绑定特定 agent——只要支持 skills 协议，就能跑。

---

## 反模式（ship 会拦你）

- ❌ "Just code it"——没有 PRD 就开始 build
- ❌ 一个 mega-commit 把几个阶段的事混一起
- ❌ `architecture.md` 和代码不同步
- ❌ "测试过了"——没有视觉回归和 API 回归
- ❌ 部署完没真回滚过
- ❌ 缺工具时 ship 默默换降级方案
- ❌ 项目小就跳过 phase 6——50 行的脚本也要 README + Makefile
- ❌ 关掉对话就以为 ship 忘了——state 在项目根，换 agent 也能续

详见 [`SKILL.md § Anti-patterns`](./SKILL.md)。

---

## 高级用法

### 多 agent 协作

state 文件是 agent 无关的 JSON，可以在不同 agent 之间接力：

```
# Claude Code 起头，做完 phase 1
# 把项目 git 提交，state 跟着走
# 切到 Codex，/ship，从 phase 2 续
```

### 自定义栈预设

`references/stack-presets.md` 决定 phase 6 生成的 Makefile 默认命令。加新栈：

1. 在 `references/stack-presets.md` 加一段
2. 命名用小写 slug（和 `state.project.stack` 里写的一致）
3. 11 个命令变量必须填全，缺哪个就 `TODO: 手填`

### 关掉某个 phase

如果你确信某个阶段不适用（比如纯 API 服务不需要 design），在 `decisions[]` 里写一条：

```json
{
  "id": "D5",
  "phase": 2,
  "decision": "skipped design phase",
  "rationale": "纯后端服务，没有 UI",
  "decided_at": "2026-06-03T10:00:00Z"
}
```

ship 不会因为这条记录生气——它接受 explicit override，**前提是你写下来**。

### 并行跑多个项目

每个项目目录一个 `.ship-state.json`，互不干扰。在终端里 `cd project-a` → `/ship`，`cd project-b` → `/ship`，是两份独立的状态。

---

## 贡献 / 修改

### 加新阶段

1. 在 `references/0N-*.md` 写 playbook（gate / 产物 / 反模式）
2. 更新 `SKILL.md` 的 phase index 表
3. 更新 `references/state-template.md` 加对应 artifact 字段
4. 在 `references/tools-matrix.md` 写依赖的工具

### 加新栈预设

见上文"自定义栈预设"。

### 改 README / Makefile 模板

直接编辑 `references/templates/*.template`——但要通知所有跑过 ship 的项目"重新 wrap 一次"，否则文档会漂移。

### 改工具检测逻辑

`scripts/detect-tools.sh` 是唯一的环境传感器。新加一个 MCP 探测，**先**在这里加，**再**在 `references/tools-matrix.md` 写明它的 fallback 路径。

---

## FAQ

**Q: ship 和直接让 agent 自由发挥有什么区别？**
A: 自由发挥没有 gate、不会写 state、不会 phase 6 收尾。ship 的核心价值是**强制**停下来签字 + 留下可审计 trail + 闭环生成交接物。

**Q: 我的项目已经写了一部分，从中间接得上去吗？**
A: 可以。在 prd.md 里写下"现状"段，state 的 `phase` 调到对应数字，ship 从那里继续。

**Q: 一定要走完 6 个阶段吗？**
A: 不。任何一个 gate 都可以 **pause**——ship 不强迫你上线。你可以只跑到 phase 3（"先有代码"），剩下的以后再说。

**Q: `npx skills add` 和软链能共存吗？**
A: 能，但别软链到同一个目录。建议：`npx skills add` 用于消费 ship，软链用于**改 ship 源码并实时生效**（开发 ship 本体时）。

**Q: ship 会自动 push 代码 / 部署吗？**
A: 不会。每个会"对外产生不可逆影响"的步骤（commit / push / deploy）都在 gate 里，由你显式批准。ship 只做"准备好"那一步。

**Q: 如果 agent 不支持 skills 协议呢？**
A: ship 的 `SKILL.md` 是入口，但 `references/0X-*.md` 是纯 markdown playbook——理论上你可以手动读着跑（虽然没人想这么做）。建议你换一个支持 skills 的 agent。

**Q: ship 跑出来的状态文件要 commit 吗？**
A: 强烈建议。它是 release record + 决策日志。`.gitignore` 里的注释也明确说"不要 gitignore"。

---

## 许可

MIT。详见 [LICENSE](./LICENSE)。
