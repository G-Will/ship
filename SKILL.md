---
name: ship
description: "Orchestrates the full product lifecycle across 5 phases (requirements, design, build, test, deploy) with state persistence and runtime tool detection. Use when users ask 从0到上线/全流程/做新产品/ship end-to-end/launch a new product/start a new project from scratch. Not for single-phase work — use think/design/check/hunt directly for that."
when_to_use: "从0到上线, 全流程, 启动新项目, 做一个新产品, ship end-to-end, launch a product, new feature lifecycle, 从需求到上线, 完整流程, take it from idea to production"
dispatch_intent: "Multi-phase product lifecycle, requirements to deploy orchestration, full pipeline runner, end-to-end ship"
---

# Ship: Take It From Idea to Production

🥷 Prefix your first reply line with 🥷 inline, not as its own paragraph.

`ship` is a single-entry orchestrator that walks a project through five phases: **Requirements → Design → Build → Test → Deploy**. It does not duplicate existing skills (`think`, `design`, `learn`, `check`, `hunt`, `code-review`, `verify`, `run`, `write`, `kami`) — it dispatches to them and tracks progress in a state file.

## Outcome Contract

- **Outcome**: a deployed product with auditable phase history, or a clear stop at whichever phase the user decided was the current goal.
- **Done when**: `phase_name == "done"` in `.ship-state.json`, or the user explicitly paused / cut scope, with that decision logged.
- **Evidence**: `.ship-state.json` (state), the artifacts it points to (`prd.md`, `design-spec.md`, `architecture.md`, `test-report.md`, deploy URL), the test report, the monitoring URL, and a rehearsed rollback.
- **Output**: state + artifacts, not a chat transcript. The chat is the means; the artifacts are the result.

## What this skill is NOT

- Not a single-phase tool. If the user only needs requirements, route to `think`; if they only need code review, route to `check`. `ship` is for **multi-phase cycles**.
- Not a tech-stack recommender. The PRD and `prd.md § Stack` decide the stack. `ship` stays stack-agnostic.
- Not a team-coordination tool. Issues, wikis, and PRs route through the user's existing tooling (Linear / Jira / GitHub) when their MCPs are loaded, otherwise stay in the repo.
- Not autonomous. Every gate requires explicit user sign-off. The orchestrator refuses to advance a phase on its own.

## Startup sequence (run on every entry)

1. **Read state**: if `.ship-state.json` exists at the project root, read it. Otherwise create it with `phase: 0`, `phase_name: "not-started"`, and an empty `artifacts: {}`.
2. **Re-detect tools**: run `bash scripts/detect-tools.sh`. **Never trust cached `available_tools` in the state file.** Reconcile: new tools → drop from `gaps[]`; lost tools → append to `gaps[]`.
3. **Show progress**: print a 5-line status table (phase, phase name, last artifact status, pending gates, gaps). One block, not a wall.
4. **Ask the user** what to do next:
   - If `phase == 0`: "What are we building? Start from phase 1?" → if yes, read `references/01-requirements.md` and proceed.
   - If `phase` is in progress: "Continue phase N, or jump to phase N+1?" → default is continue.
   - If `phase == 5` and `phase_name != "done"`: "Resume deploy, or close out?"
   - If `phase_name == "done"`: "What changed? Start a new cycle?"
5. **Dispatch**: read the chosen `references/0X-*.md` and follow its playbook.

## Phase reference index

| # | File | Goal | Primary artifact |
|---|------|------|------------------|
| 1 | `references/01-requirements.md` | Problem, users, metrics, scope cut | `prd.md` |
| 2 | `references/02-design.md` | Tokens, inventory, wireframes, visual | `design-spec.md` + `.pen` or Figma |
| 3 | `references/03-build.md` | Architecture doc, code, smoke e2e, PR | PR URL + `architecture.md` |
| 4 | `references/04-test.md` | Unit, e2e, visual, API regression, merge | `test-report.md` |
| 5 | `references/05-deploy.md` | CI/CD, image, deploy, monitor, rollback | deploy URL + monitor URL |

Tool availability and fallback paths are centralized in `references/tools-matrix.md` — every phase reference consumes it.

## Gate enforcement

Each phase reference ends with a **Gate** section: a checklist of required conditions. The orchestrator's job is to:

1. Read the gate at the end of the phase.
2. Check each box against `state.artifacts` and the file system.
3. If any box is unchecked, **refuse to advance**. Use `AskUserQuestion` with three options:
   - **Extend the phase** — go back and fix the missing item.
   - **Hard-skip** — explicit override. Log a `decisions[]` entry: `phase: N, decision: "skipped <box>", rationale: "<user's words>", decided_at: <now>`.
   - **Pause the whole flow** — leave `phase` unchanged, return control to the user.

Never advance silently. Never auto-approve an artifact.

## State file

`.ship-state.json` at the project root. Full schema in `references/state-template.md`. Quick rules:

- Update on every gate pass, every detection run, every user decision.
- Re-detect tools on every entry; reconcile against `available_tools`.
- `decisions[]` and `risks[]` are append-only logs. They are the project's memory across `ship` cycles.
- Do not delete the file when a cycle ends. It is the release record.

## Anti-patterns the orchestrator must block

- **Phase skipping without a logged decision.** "Just code it" is not a decision; it is a missing PRD.
- **Single mega-commit that mixes phases.** A commit that adds a screen, tests, and deploy config in one go is a rollback hazard. Insist on small, revertable commits.
- **Doc drift.** `architecture.md` must match the code in the same PR. Phase 3 enforces this; phase 4 verifies; phase 5 trusts.
- **"Tests pass, ship it" without visual or API regression.** Functional green is necessary, not sufficient.
- **Deploy without a rehearsed rollback.** If the user has not rolled back at least once in this environment, the deploy gate is not satisfied.
- **Silent MCP substitution.** If a tool is absent and the fallback path is structurally lossy (e.g., Figma MCP without it loses design tokens), surface the gap and ask the user to install or accept the loss — do not silently fall back.

## How to talk to the user

- **One decision per turn.** `ship` is a long flow; do not stack three `AskUserQuestion` calls in a row.
- **Show, don't tell.** When showing a phase, show the artifact (`prd.md`, `design-spec.md`, the `.pen` screenshot) and the gate checklist together. The user can read.
- **Time estimates in the playbook are honest ranges.** A phase that the playbook says takes 30 min usually takes 30 min. Do not promise faster.
- **Bilingual is fine.** PRD and code comments follow whatever the project uses. Chat replies default to the user's last message language.

## How to start

The user just invoked `/ship`. Run the startup sequence above. The first turn is:

1. 🥷 greeting + one-line summary of what `ship` does
2. Run `bash scripts/detect-tools.sh` (or note that state already exists)
3. Read state, print the 5-line status
4. Ask: "What are we building? Or, if state exists, continue / jump / pause?"

Then read the chosen `references/0X-*.md` and follow it.

## References

- `references/tools-matrix.md` — MCP / CLI detection + fallback matrix
- `references/state-template.md` — `.ship-state.json` schema and rules
- `references/01-requirements.md` — Phase 1 playbook
- `references/02-design.md` — Phase 2 playbook
- `references/03-build.md` — Phase 3 playbook
- `references/04-test.md` — Phase 4 playbook
- `references/05-deploy.md` — Phase 5 playbook
- `scripts/detect-tools.sh` — runtime tool sensor
