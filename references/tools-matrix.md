# Tools Matrix

Each phase requires certain tools. `scripts/detect-tools.sh` reports availability; `.ship-state.json` caches the result. **Never assume** a tool is present — re-detect on every ship skill entry. Every `references/0X-*.md` file consumes this matrix to pick the right path.

## MCP / CLI detection

| Tool | Detection signal | Used in phase | Fallback when absent |
|------|------------------|---------------|----------------------|
| Figma MCP | `FIGMA_TOKEN` env or `~/.config/figma-mcp/config.json` | 2. Design | Manual Figma export → markdown spec with screenshot links |
| Pencil MCP | `.pen` files in repo (always loaded in this session) | 2. Design | (always available) |
| GitHub MCP | `GITHUB_TOKEN` / `GH_TOKEN` / `~/.config/gh/hosts.yml` | 3. Build, 5. Deploy | `gh` CLI + manual PR template |
| GitHub Actions | piggybacks on GitHub MCP detection | 5. Deploy | Manual `gh workflow run` + cron reminder |
| Linear MCP | `LINEAR_API_KEY` env | 1. Requirements | Issues tracked in `prd.md` + GitHub Issues |
| Jira MCP | `JIRA_API_TOKEN` env | 1. Requirements | Issues tracked in `prd.md` |
| Notion MCP | `NOTION_API_KEY` env | 1. Requirements | PRD stays in repo (`prd.md`) |
| Context7 MCP | `CONTEXT7_API_KEY` env | 3. Build | `WebFetch` on official docs |
| Postman MCP | `POSTMAN_API_KEY` env | 4. Test | Bruno CLI / `curl` regression scripts |
| Bruno CLI | `bru` on PATH | 4. Test | `curl` + Bash test scripts |
| Playwright | `playwright` or `npx` on PATH | 4. Test | `curl` smoke + manual screenshot diff |
| Docker MCP | `docker` on PATH | 5. Deploy | Dockerfile template + manual image build |

## Skill routing (existing skills reused, not duplicated)

| Tool family | Primary skill | Backup skill |
|-------------|---------------|--------------|
| Planning / brainstorming | `think` (lightweight) | `learn` |
| Research | `learn` | WebFetch |
| Visual design (screenshot-driven) | `design` | `frontend-design` (code-first) |
| Code review | `check` / `code-review` | `simplify` |
| Refactor / simplify | `simplify` | `code-review` |
| Verify a change works | `verify` / `run` | `hunt` (if it doesn't) |
| Debug a failure | `hunt` | `code-review` |
| Release / pre-merge gate | `check` | manual checklist |
| Prose polish (PRD, release notes) | `write` | direct |
| Long-form docs (architecture, runbook) | `kami` | direct |
| Scheduled jobs (DB backup, health ping) | `CronCreate` / `ScheduleWakeup` | system cron |

## Custom asks from `todo.md` and how they map

| Original ask | Replacement in ship | Why |
|--------------|---------------------|-----|
| `brainstorming` skill | `think` (lightweight mode) | Same intent, already exists, lower overhead |
| `imagegen` skill | `design` skill internal image prompt | No need for a wrapper; image gen is a single tool call |
| `schedule` skill | `CronCreate` / `ScheduleWakeup` | Native, more flexible, fewer moving parts |
| `skill-architecture.md` | per-project `architecture.md` template in phase 3 | Was project-specific; ship standardizes the path and gate |
| `Figma设计稿-*.md` notes | Auto-derived from Figma MCP / pencil MCP | Manual note-taking was the friction; tool removes it |
| `Bash + tsc --noEmit` | Still used, as the hard gate in phase 3 | Unchanged |

## How phase references consume this matrix

Every `references/0X-*.md` follows this pattern in its "Tool selection" section:

```
1. Run `scripts/detect-tools.sh` once at the top of the phase.
2. For each required tool:
   - If available → MCP path (faster, fewer manual steps, structured data)
   - If absent   → markdown / Bash fallback (still shippable, just slower)
3. Write which path was taken into `.ship-state.json` under `paths_taken.<phase>`.
4. If a tool is needed and absent, do NOT silently substitute — surface the gap
   in `state.gaps[]` and ask the user whether to install or proceed in fallback mode.
```

## When to ask the user to install a tool

Default behavior: **fallback is always acceptable** for one-off work. Recommend installation when:

- The user is starting a **new project** and the tool will be reused across many cycles
- The fallback path is **structurally lossy** (e.g., Figma MCP without it loses design tokens)
- The user's role **requires** the tool (e.g., a designer on a team should install Figma MCP)
