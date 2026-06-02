# {{PROJECT_NAME}}

> {{PROJECT_TAGLINE}}

[![status]({{STATUS_BADGE_URL}})]({{DEPLOY_URL}})
[![version]({{VERSION_BADGE_URL}})]({{REPO_URL}})
{{#LICENSE_BADGE_URL}}[![license]({{LICENSE_BADGE_URL}})]({{LICENSE_URL}}){{/LICENSE_BADGE_URL}}

## 这是什么

{{PROJECT_DESCRIPTION}}

> 源自 `prd.md § Problem` —— 谁在痛，痛在哪里，多久痛一次。

## 主要功能

{{#FEATURES}}
- **{{FEATURE_NAME}}** — {{FEATURE_DESCRIPTION}}
  - 验收标准: {{FEATURE_AC}}
{{/FEATURES}}

## 技术栈

| 层 | 选型 | 备注 |
|---|---|---|
| 运行时 | {{RUNTIME}} | |
| 框架 | {{FRAMEWORK}} | |
| 数据层 | {{DATABASE}} | |
| 部署目标 | {{HOSTING}} | |
| 其它 | {{OTHER_STACK}} | |

> 完整模块图见 [`architecture.md`](./architecture.md)。

## 快速开始

```bash
# 1. 安装依赖
make install

# 2. 启动开发服务
make dev

# 3. 浏览器打开 http://localhost:{{DEV_PORT}}
```

## 常用命令

> 全部命令在 [`Makefile`](./Makefile) 里定义。运行 `make` 或 `make help` 看完整列表。

| 命令 | 作用 |
|---|---|
| `make install` | 安装依赖 |
| `make dev` | 启动开发服务器（带热重载） |
| `make build` | 构建生产产物 |
| `make start` | 启动生产服务 |
| `make stop` | 停止运行中的服务 |
| `make test` | 跑全套测试（unit + e2e） |
| `make test-unit` | 只跑单元测试 |
| `make test-e2e` | 只跑端到端测试 |
| `make lint` | 跑 linter |
| `make typecheck` | 跑类型检查 |
| `make format` | 自动格式化代码 |
| `make status` | 查看服务运行状态 |
| `make logs` | 查看服务日志 |
| `make clean` | 清理构建产物和临时文件 |

## 部署

| 项 | 值 |
|---|---|
| 生产 URL | {{DEPLOY_URL}} |
| 监控面板 | {{MONITOR_URL}} |
| 当前版本 | `{{RELEASE_TAG}}`（commit `{{RELEASE_SHA}}`） |
| 回滚命令 | `{{ROLLBACK_COMMAND}}` |

> 完整的部署 / 回滚流程见 [`architecture.md § Deployment`](./architecture.md#deployment) 和 [`test-report.md`](./test-report.md)。

## 项目结构

```
{{TREE_VIEW}}
```

## 测试

- **单元测试**: {{UNIT_TEST_COMMAND}} — 覆盖 `lib/` 和 `db/` 的关键路径
- **E2E 测试**: {{E2E_TEST_COMMAND}} — 覆盖 `design-spec.md § Key flows` 列出的核心流程
- **视觉回归**: {{VISUAL_TEST_COMMAND}}
- **API 回归**: {{API_TEST_COMMAND}}

详细结果见 [`test-report.md`](./test-report.md)。

## 路线图 / TODO

> 这一节是 ship 留给项目的"未完成"清单。新发现的工作项直接追加在这里，不要散落在 issue tracker 和 wiki 里。

### 来自 PRD 的开放问题

{{#OPEN_QUESTIONS}}
- [ ] {{OPEN_QUESTION_TEXT}} — 负责人: {{OPEN_QUESTION_OWNER}}
{{/OPEN_QUESTIONS}}

### 来自风险登记的缓解动作

{{#RISKS}}
- [ ] **{{RISK_ID}}** — {{RISK_DESCRIPTION}} → 缓解: {{RISK_MITIGATION}}
{{/RISKS}}

### 后续可能要做的事

<!-- 每次 ship 周期结束后，把"差点做但被砍了"的需求追加到这一节 -->

- [ ] {{FUTURE_IDEA_1}}
- [ ] {{FUTURE_IDEA_2}}

## 文档索引

| 文档 | 内容 |
|---|---|
| [`prd.md`](./prd.md) | 需求 / 用户故事 / 范围 |
| [`design-spec.md`](./design-spec.md) | 设计 token / 屏幕清单 / 关键流程 |
| [`architecture.md`](./architecture.md) | 架构 / 模块图 / 数据模型 / 部署 |
| [`test-report.md`](./test-report.md) | 测试结果 / 视觉回归 / 已知问题 |
| [`.ship-state.json`](./.ship-state.json) | ship 流程的状态机记录（审计用） |

## 联系

- 维护者: {{OWNER_NAME}} ({{OWNER_CONTACT}})
- 上线值班: {{ONCALL_NAME}} ({{ONCALL_CONTACT}})

---

> 本 README 由 [`ship`](https://github.com/your-org/ship) skill 在收尾阶段自动生成。
> 重新生成: `make wrap` 或在项目根目录跑 `/ship` 进入 phase 6。
