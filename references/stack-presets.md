# Stack Presets

Phase 6（wrap-up）根据 `state.project.stack` 选默认命令填进生成的 `Makefile`。这一节是命令预设表。

## 用法

```bash
# ship 在 phase 6 读这一节，根据 stack 选预设
# 例: stack = ["nextjs", "prisma", "vercel"]
#     → 选 nextjs 预设
#     → Makefile 的 INSTALL_CMD = "npm install" 之类
```

匹配规则：取 `state.project.stack[]` 第一个被本表覆盖的 key 作为预设名。

## 预设表

### `nextjs` (Next.js / React)

```makefile
INSTALL_CMD   = npm install
DEV_CMD       = npm run dev
BUILD_CMD     = npm run build
START_CMD     = npm start
TEST_CMD      = npm test
TEST_UNIT_CMD = npm test -- --testPathPattern=unit
TEST_E2E_CMD  = npx playwright test
LINT_CMD      = npm run lint
TYPECHECK_CMD = npx tsc --noEmit
FORMAT_CMD    = npx prettier --write .
CLEAN_TARGETS = node_modules .next .turbo out
DEV_PORT      = 3000
```

### `vite` (Vite + React/Vue/Svelte)

```makefile
INSTALL_CMD   = npm install
DEV_CMD       = npm run dev
BUILD_CMD     = npm run build
START_CMD     = npm run preview
TEST_CMD      = npm test
TEST_UNIT_CMD = npm test -- --run
TEST_E2E_CMD  = npx playwright test
LINT_CMD      = npm run lint
TYPECHECK_CMD = npx tsc --noEmit
FORMAT_CMD    = npx prettier --write .
CLEAN_TARGETS = node_modules dist
DEV_PORT      = 5173
```

### `node-cli`

```makefile
INSTALL_CMD   = npm install
DEV_CMD       = npm run dev
BUILD_CMD     = npm run build
START_CMD     = node dist/index.js
TEST_CMD      = npm test
TEST_UNIT_CMD = npm test
TEST_E2E_CMD  = npm test -- --testPathPattern=e2e
LINT_CMD      = npm run lint
TYPECHECK_CMD = npx tsc --noEmit
FORMAT_CMD    = npx prettier --write .
CLEAN_TARGETS = node_modules dist
DEV_PORT      =
```

### `python` (FastAPI / Flask / Django 通用)

```makefile
INSTALL_CMD   = poetry install
DEV_CMD       = poetry run uvicorn main:app --reload --port $(PORT)
BUILD_CMD     = poetry build
START_CMD     = poetry run uvicorn main:app --host 0.0.0.0 --port $(PORT)
TEST_CMD      = poetry run pytest
TEST_UNIT_CMD = poetry run pytest tests/unit
TEST_E2E_CMD  = poetry run pytest tests/e2e
LINT_CMD      = poetry run ruff check .
TYPECHECK_CMD = poetry run mypy .
FORMAT_CMD    = poetry run ruff format .
CLEAN_TARGETS = dist .pytest_cache .mypy_cache .ruff_cache __pycache__
DEV_PORT      = 8000
```

### `go` (CLI / API)

```makefile
INSTALL_CMD   = go mod download
DEV_CMD       = go run .
BUILD_CMD     = go build -o bin/app .
START_CMD     = ./bin/app
TEST_CMD      = go test ./...
TEST_UNIT_CMD = go test ./internal/...
TEST_E2E_CMD  = go test ./test/e2e/...
LINT_CMD      = golangci-lint run
TYPECHECK_CMD = go vet ./...
FORMAT_CMD    = gofmt -w .
CLEAN_TARGETS = bin
DEV_PORT      = 8080
```

### `library` (Node)

```makefile
INSTALL_CMD   = npm install
DEV_CMD       = npm run dev
BUILD_CMD     = npm run build
START_CMD     =  # 库无 start
TEST_CMD      = npm test
TEST_UNIT_CMD = npm test
TEST_E2E_CMD  = npm test -- --testPathPattern=e2e
LINT_CMD      = npm run lint
TYPECHECK_CMD = npx tsc --noEmit
FORMAT_CMD    = npx prettier --write .
CLEAN_TARGETS = node_modules dist lib
DEV_PORT      =
```

### `unknown` / fallback

`unknown` 预设的 Makefile 命令**全部留空** + 顶部加注释："ship 没有识别这个栈，请手填命令变量"。

```makefile
INSTALL_CMD   =  # TODO: 手填
DEV_CMD       =  # TODO: 手填
...
```

用户编辑后再次跑 `make wrap`，README 不会变（README 不依赖命令），但 `make help` 即可用。

## 添加新栈

1. 在本文件加一段
2. 命名风格用栈的小写 slug（和 `state.project.stack` 里写的一致）
3. **必须**填 11 个命令变量（缺哪个就 `TODO: 手填`）
4. 在 `tools-matrix.md` 的 fallback 表里加一行说明"此栈走 unknown 预设"

## 多栈项目

如果项目同时有前端和后端（`stack: ["nextjs", "python"]`）：

- 默认按第一个匹配的栈填 Makefile
- README 里的命令列表会包含**所有栈的命令**（由 ship 合并）
- 用户如果嫌多，可以在生成后手删 Makefile 里的部分 target
