# Phase 3: Build

## Goal

From approved design to a working branch with an `architecture.md` that reflects the code as it ships. Every commit must be individually revertable. The PR is the contract with the rest of the team.

## Tool selection

1. Re-run `scripts/detect-tools.sh`.
2. Pick the path per tool:

| Need | MCP path | Fallback path |
|------|----------|---------------|
| Fresh framework docs | Context7 MCP if `context7: true` | `WebFetch` on official docs site |
| Branch / PR | GitHub MCP if `github: true` | `gh` CLI; if both absent, manual git commands and a `pr-description.md` template |
| Code review | `code-review` skill | `simplify` |
| Verify change works | `verify` / `run` skill | `Bash` + manual smoke |
| Debug a failure | `hunt` skill | `code-review` skill |
| Polish doc prose | `kami` skill | `write` skill |

3. Record the path in `.ship-state.json` under `paths_taken.build`.

## Playbook

### Step 1. Architecture first (30 min)
- Create or update `architecture.md` at project root. Use `kami` for the layout.
- Required sections: stack, module map, data model, key flows (from phase 2), deployment target, known risks.
- This is the doc that lets the next person onboard in 15 minutes. Treat it as code: it lives in the repo and is updated every PR.

### Step 2. Branch and scaffold (15 min)
- `git checkout -b feat/<short-slug>` from the default branch.
- Scaffold the project: framework, package manager, linter, formatter, type checker.
- Commit the scaffold separately so the diff is reviewable.

### Step 3. Implement per design (variable)
- Pull tokens from `design-spec.md § Tokens` into the code's theme / config file.
- Implement components in the order: layout → static → stateful → data → API.
- After each component: small commit, with the message format `feat: <what> (<which screen>)`.
- Do **not** write tests in this step. Phase 4 owns that. (Smoke checks are fine; full coverage is not.)

### Step 4. Smoke e2e (30 min)
- One happy-path e2e per key flow in `design-spec.md § Key flows`. Plain `curl` or a single Playwright spec.
- This is the gate. If the smoke fails, do not open the PR.

### Step 5. Type check + lint
- `tsc --noEmit` (or the framework equivalent) must exit 0.
- Linter must exit 0. No warnings allowed in new code.

### Step 6. Update architecture.md
- If the implementation diverged from the doc, update the doc in the same PR. Doc and code land together.

### Step 7. Self-review before opening
- Run `code-review` on the diff. Fix what it can fix safely. Surface the rest.
- Run `simplify` for reuse / altitude cleanups. Reject any change that risks regression.
- Run `verify` (or `run` if a dev server is involved) to confirm the app still works.

### Step 8. Open the PR
- Use `gh pr create` (or GitHub MCP) with a description that quotes the user stories it covers and the design screens it implements.
- Add a "How to verify" section: commands and clicks a reviewer can run in under 5 minutes.

### Step 9. Hand off
- Record the PR URL in `state.artifacts.pr_url`.
- The build phase ends at PR-open, not PR-merge. Merging belongs to phase 4 (test sign-off) and phase 5 (deploy trigger).

## Gate

Before advancing to phase 4, all must be true:

- [ ] PR is open and URL recorded in `state.artifacts.pr_url`
- [ ] `tsc --noEmit` (or equivalent) exits 0
- [ ] Linter exits 0 with no new warnings
- [ ] At least one smoke e2e per key flow is green
- [ ] `architecture.md` is updated to match the code in the PR
- [ ] PR description includes a "How to verify" section

If any box is unchecked, the orchestrator must ask whether to extend the phase or hard-skip (and log a `decisions[]` entry).

## Artifact template: `architecture.md`

```markdown
# Architecture: <Product Name>

## Stack
- Runtime: <e.g. Node 20, Python 3.12>
- Framework: <e.g. Next.js 15, FastAPI>
- Database: <e.g. Postgres 16, SQLite>
- Hosting: <e.g. Vercel, Fly.io, K8s>

## Module map
- `app/` — routes and pages
- `components/` — UI components
- `lib/` — shared utilities
- `db/` — schema, migrations, seed
- `tests/` — test code

## Data model
- <Entity>: <fields, relations>
- <Entity>: <fields, relations>

## Key flows
1. <Flow name> (from design-spec.md)
   - Trigger: <event>
   - Path: A → B → C
   - Side effects: <db writes, external calls>
2. ...

## Deployment
- Target: <platform>
- Pipeline: <GitHub Actions / Vercel / manual>
- Rollback: <single commit revert; cite the convention>

## Known risks
- R1: <risk> → mitigation: <one line>
- R2: ...

## Open questions
- <anything that blocks test or deploy, with a named owner>
```

## Common pitfalls

- **Building before locking architecture.** Architecture first, then code. Reverse order is "we'll just refactor later", which never happens.
- **One giant commit.** Keep commits small and revertable. `git revert <sha>` is your rollback; if a commit is too big to revert, the PR is too big to merge.
- **Doc drift.** If `architecture.md` does not match the code, it is a bug, not a doc problem. Fix it in the same PR.
- **Skipping smoke e2e.** Phase 4 owns full coverage, but phase 3 must prove the dev server boots and the happy path works. No "I'll test later".
- **Opening the PR with failing CI.** Treat CI red as a build stop. Fix or revert; do not "let the reviewer sort it out".
