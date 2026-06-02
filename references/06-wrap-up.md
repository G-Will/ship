# Phase 6: Wrap-up

## Goal

把刚刚上线的项目打包成一份**自描述、可一键运行**的产物。`ship` 流程的最后一步不是"再 deploy 一次"，而是确保下一个接手的人（也可能是三个月后的你）打开项目根目录就能：

- 看 5 分钟 `README.md` 知道这是什么、怎么跑、谁能联系
- 跑 `make` / `make help` 看到所有常用命令
- 看 `TODO` 段知道哪些事被砍了、哪些是已知风险

**`ship` 在 phase 5 之后的最后一口气，是为新项目铺好台阶。**

## Tool selection

不需要新的 MCP。`Write` 工具即可，模板在 `references/templates/`。

| 需要 | 路径 |
|------|------|
| 生成 README.md | `references/templates/README.template.md` + `Write` |
| 生成 Makefile | `references/templates/Makefile.template` + `Write` |
| 读取上游产物 | 读 `prd.md` / `design-spec.md` / `architecture.md` / `.ship-state.json` |

## Playbook

### Step 1. 收集上游产物（5 min）
读以下文件，没有就停下来问用户：

- `.ship-state.json` — 项目名、stack、deploy URL、monitor URL、risks、decisions
- `prd.md` — 描述、用户故事、范围、开放问题
- `design-spec.md` — token、屏幕清单
- `architecture.md` — 模块图、栈选型
- `test-report.md` — 测试命令、覆盖率

> 如果 phase 1–4 任何一个产物缺失，phase 6 的 README 也只能是占位。先回去补上游。

### Step 2. 选 stack 预设（3 min）
`.ship-state.json → project.stack[]` 已经写好了栈选型。根据栈选 `references/stack-presets.md` 里的预设填 Makefile 的 `INSTALL_CMD` / `DEV_CMD` / `BUILD_CMD` 等变量。

支持的栈预设（不够就加）：

| stack 关键字 | 预设 |
|---|---|
| `nextjs` / `react` | npm 系列 |
| `vite` | npm 系列 |
| `python` / `fastapi` / `django` | poetry / pip 系列 |
| `go` | go toolchain |
| `cli` (Node) | npm + bin |
| `cli` (Go) | go build |
| `library` | 见 preset |
| `unknown` | 留空让用户手填 |

如果 `state.project.stack` 为空，**停下来问用户**，不要瞎猜。

### Step 3. 渲染 README.md（5 min）
从 `references/templates/README.template.md` 出发，把占位符替换为真实值。规则：

- `{{PROJECT_NAME}}` ← `state.project.name`
- `{{PROJECT_TAGLINE}}` ← `prd.md` 第一段的第一句话（自己摘）
- `{{PROJECT_DESCRIPTION}}` ← `prd.md § Problem`
- `{{FEATURES}}` ← `prd.md § User stories`（每个故事一个 bullet）
- `{{STACK}}` / `{{RUNTIME}}` / `{{FRAMEWORK}}` / `{{DATABASE}}` / `{{HOSTING}}` ← `state.project.stack` 拆分
- `{{DEPLOY_URL}}` ← `state.artifacts.deploy_url.url`（如果已批准）
- `{{MONITOR_URL}}` ← `state.artifacts.monitor_url.url`
- `{{OPEN_QUESTIONS}}` ← `prd.md § Open questions`
- `{{RISKS}}` ← `state.risks[]`
- `{{TREE_VIEW}}` ← 跑 `tree -L 2 -I 'node_modules|.git|.next|dist'`（不超过 2 层）
- `{{RELEASE_TAG}}` / `{{RELEASE_SHA}}` ← `git describe --tags` / `git rev-parse --short HEAD`
- `{{OWNER_NAME}}` / `{{ONCALL_NAME}}` ← 问用户

**不要自动生成**：
- License 徽章（如果用户没说就不加）
- 截图（README 里不引不存在的图）

### Step 4. 渲染 Makefile（3 min）
从 `references/templates/Makefile.template` 出发，按 `stack-presets.md` 填入默认命令变量。

最少要保证这些 target 能用：

- `help` / `install` / `dev` / `build` / `start` / `stop` / `status` / `logs`
- `test` / `test-unit` / `test-e2e`
- `lint` / `typecheck` / `format` / `clean`
- `restart` / `wrap`

如果某个 target 在当前栈不适用（比如 Python 项目没有 `typecheck`），**保留 target 但把命令留空** + 在文件顶部加一行注释解释"此栈不支持，跳过"。这样 `make help` 输出始终是完整的，跨栈对比时不会"咦这个项目怎么少了几个命令"。

### Step 5. 写两个文件（1 min）
- `README.md` 在项目根
- `Makefile` 在项目根

### Step 6. 自我校验（2 min）
跑下面这 4 个检查，全过才能进 gate：

```bash
# 1. README 存在且不是模板原样（说明 ship 真的填了）
test -f README.md && ! grep -q "{{PROJECT_NAME}}" README.md

# 2. Makefile 存在且能跑 help
test -f Makefile && make -n help >/dev/null

# 3. README 里的命令和 Makefile 里的 target 一致
#    (粗略检查: README 提到的每个 make xxx 都在 Makefile 里定义)
grep -oE 'make [a-z-]+' README.md | sort -u | sed 's/make //' | while read t; do
  grep -q "^$$t:" Makefile || echo "WARN: README 提到 make $$t 但 Makefile 里没定义"
done

# 4. 至少一个 make target 真的能跑通（不报错）
make help
```

任何一条挂了都回去修。

### Step 7. 更新 state（1 min）
往 `.ship-state.json` 加两个 artifact：

```json
"artifacts": {
  "...": "...",
  "README.md":   { "status": "approved", "path": "README.md",   "signed_off_at": "<iso>" },
  "Makefile":    { "status": "approved", "path": "Makefile",    "signed_off_at": "<iso>" }
}
```

把 `phase` 推到 `6`，`phase_name` 设为 `"done"`。

### Step 8. 通知用户（1 min）
告诉用户：

- `README.md` 已生成在 `<path>`
- `Makefile` 已生成在 `<path>`
- 跑 `make help` 看命令
- 任何不喜欢的地方告诉我，下次 `make wrap` 会重新生成（不覆盖源码，只覆盖这两个文件）

## Gate

进入"完成"前全部必须为真：

- [ ] `README.md` 在项目根，没有未替换的 `{{...}}` 占位符
- [ ] `Makefile` 在项目根，`make help` 退出 0
- [ ] README 里提到的每个 `make <target>` 都在 Makefile 里定义
- [ ] `.ship-state.json` 包含 `README.md` 和 `Makefile` 两个 artifact 且 status=approved
- [ ] `phase == 6` 且 `phase_name == "done"`

如果用户要求"先别生成 README / Makefile"，允许 skip，但必须 `decisions[]` 里写明："phase 6 skipped — user wants to hand-write docs"，且把 `phase_name` 设为 `"done-skipped-wrap"` 而非 `"done"`。

## 常见反模式

- **README 是 LLM 散文**。把 `prd.md` 原文复制粘贴 10 段不叫 README。摘、压缩、留链接。
- **Makefile 写了但跑不动**。"理论上 `make dev` 应该起 next dev" 是不行的。`make help` 退出 0 不算，`make <真的被 README 提到的 target>` 必须真能跑（或至少给清晰错误）。
- **TODO 段是装饰**。`## TODO` 写 5 行 `// later` 然后再也没更新过。TODO 段必须包含具体的 owner 和"何时回来看"。
- **覆盖用户的代码**。`ship` 只生成 `README.md` 和 `Makefile`，不碰源码。如果用户已经手写了 README，`ship` 应该问"覆盖 / 追加 / 跳过"而不是默默覆盖。
- **栈判断出错**。把 `state.project.stack` 写错（比如 `vite` 写成 `nextjs`），然后 Makefile 全跑 npm 命令。phase 3 的架构 doc 和 phase 6 的 Makefile 必须来自同一份 stack 信息。

## 如何"重跑" phase 6

```bash
# 方式 1: 在项目根跑 /ship，会自动检测 phase 6 是否完成
#         如果 artifact 都 approved，提示"已 done，要重新生成吗？"

# 方式 2: 直接 make wrap（如果 ship 之前已经生成了 Makefile）
make wrap
```

`make wrap` 调的是 `scripts/ship-wrap.sh`（phase 6 自动一并写到目标项目根），它做的事和 phase 6 一样：读 state、读 prd、读 architecture、重新渲染两个文件、跑校验。

## 维护

新增栈预设：在 `references/stack-presets.md` 加一段。模板改文案：直接编辑 `references/templates/README.template.md` / `Makefile.template`，**但要通知所有跑过 ship 的项目"重新 wrap 一次"**，否则文档会漂移。
