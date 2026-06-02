# State Template: `.ship-state.json`

The orchestrator writes this file at the project root on every ship skill entry. It makes the workflow **re-entrant** (you can stop and resume) and **auditable** (you can see exactly which path was taken and which artifacts are signed off).

## When to write

- **Create** on first `/ship` invocation. If absent, the orchestrator creates it with `phase: 0` and `artifacts: {}`.
- **Update** after every gate pass, every tool detection run, and every user decision.
- **Never trust** a stale state file — re-run `scripts/detect-tools.sh` on every entry and reconcile.

## Schema

```json
{
  "schema_version": 1,
  "project": {
    "name": "string",
    "type": "web | mobile | cli | api | library",
    "stack": ["nextjs", "prisma", ...],
    "created_at": "ISO-8601",
    "last_updated": "ISO-8601"
  },
  "phase": 0,
  "phase_name": "string (requirements | design | build | test | deploy | wrap | done)",
  "available_tools": {
    "mcps": { "figma": false, "github": false, "...": "..." },
    "clis":  { "gh": false, "docker": true, "...": "..." }
  },
  "paths_taken": {
    "requirements": "figma-mcp | markdown | linear | jira",
    "design":       "figma-mcp | pencil | markdown",
    "build":        "github-mcp | gh-cli | manual",
    "test":         "playwright-mcp | playwright-cli | curl",
    "deploy":       "github-actions | vercel-cli | manual",
    "wrap":         "ship-builtin | manual"
  },
  "artifacts": {
    "prd.md":          { "status": "draft|approved|missing", "path": "prd.md", "signed_off_at": "ISO-8601" },
    "design-spec.md":  { "status": "...", "path": "...", "signed_off_at": "..." },
    "design.figma":    { "status": "...", "url": "..." },
    "design.pen":      { "status": "...", "path": "..." },
    "architecture.md": { "status": "...", "path": "..." },
    "pr_url":          { "status": "...", "url": "..." },
    "test-report.md":  { "status": "...", "path": "..." },
    "deploy_url":      { "status": "...", "url": "..." },
    "monitor_url":     { "status": "...", "url": "..." },
    "README.md":       { "status": "...", "path": "README.md", "signed_off_at": "..." },
    "Makefile":        { "status": "...", "path": "Makefile",  "signed_off_at": "..." }
  },
  "pending_gates": [
    "phase 1: success metrics defined",
    "phase 2: token system decided",
    "phase 3: tsc passes + e2e smoke green",
    "phase 4: visual regression signed off",
    "phase 5: rollback path verified",
    "phase 6: README + Makefile present and self-consistent"
  ],
  "gaps": [
    "Linear MCP absent — issues tracked in prd.md",
    "Figma MCP absent — design-spec.md is hand-written"
  ],
  "decisions": [
    { "id": "D1", "phase": 1, "decision": "...", "rationale": "...", "decided_at": "..." }
  ],
  "risks": [
    { "id": "R1", "phase": 2, "description": "...", "mitigation": "..." }
  ]
}
```

## Field rules

| Field | Rule |
|-------|------|
| `phase` | Integer 0–6. 0 = not started, 5 = deployed, 6 = wrapped up. |
| `phase_name` | String label for the current phase. `done` requires `phase == 6` and `README.md` + `Makefile` both `approved`. |
| `available_tools` | Mirror of `detect-tools.sh` output. Re-run on every entry. |
| `paths_taken` | Record which path (MCP vs fallback) was actually used per phase, not what was available. |
| `artifacts[].status` | `missing` → `draft` → `approved`. Only `approved` counts as a passed gate. |
| `artifacts[].signed_off_at` | Set when the user explicitly approves the artifact. Never auto-approve. |
| `pending_gates` | Active gate items for the current phase. Cleared when phase advances. |
| `gaps` | Tools the orchestrator wanted but did not have. Surfaced to user once, then persisted. |
| `decisions` | Append-only log of consequential choices (stack, third-party, scope cut). |
| `risks` | Append-only log of identified risks and how they are being handled. |

## How the orchestrator uses it

1. **Entry**: read `phase` → resume from there. If `phase == 0`, ask the user which phase to start (or default to 1).
2. **Detection**: re-run `detect-tools.sh`, compare with `available_tools`. New tools → log to `gaps` removal. Lost tools → log to `gaps` addition.
3. **Gate enforcement**: at the end of every phase, scan `artifacts` for the required keys. Any with `status != approved` → refuse to advance. Use `AskUserQuestion` to force an explicit "approve / extend / skip" decision.
4. **Phase advance**: bump `phase` + `phase_name`, clear `pending_gates`, leave everything else intact for audit.
5. **Done**: when `phase == 6` and `artifacts["README.md"].status == approved` and `artifacts["Makefile"].status == approved`, set `phase_name = "done"`. Do not delete the file — keep it as the project's release record.

## Manual override (use sparingly)

If the user hand-edits `.ship-state.json` (e.g., to mark an artifact approved without going through the gate), the orchestrator should:

- Re-detect tools (never trust the file blindly)
- Re-confirm via `AskUserQuestion` at the next gate
- Log the override in `decisions[]` with `rationale: "manual override by user"`

This makes the file honest without making it untouchable.
