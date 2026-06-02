# Phase 1: Requirements

## Goal

Turn a fuzzy idea into a signed-off `prd.md` that every later phase can quote. Stop here if the scope, success metric, or non-scope is still unclear. The fastest way to wreck a build is to skip this phase.

## Tool selection

1. Re-run `scripts/detect-tools.sh` (do not trust cached state).
2. Pick the path per tool availability:

| Need | MCP path | Fallback path |
|------|----------|---------------|
| Brainstorm alternatives | (always) → invoke `think` lightweight mode | `learn` to surface similar products |
| Research existing solutions | (always) → invoke `learn` | `WebFetch` on official docs / competitor sites |
| Track issues | Linear MCP **or** Jira MCP if available | Issues stay in `prd.md` § Stories; create GitHub Issues when `gh` CLI is present |
| Sync to team wiki | Notion MCP if available | PRD stays in repo (`prd.md`) — commit it |
| Polish prose | (always) → invoke `write` | direct edit |

3. Record the chosen path in `.ship-state.json` under `paths_taken.requirements`.
4. If Linear/Jira is requested but absent, add an entry to `state.gaps[]` and ask the user once whether to install or proceed in fallback.

## Playbook

### Step 1. Frame the problem (5 min)
Use `think` in lightweight mode. Output a one-line problem statement: who hurts, how, and how often. If you cannot fill all three, you do not have a problem yet — go back to the user.

### Step 2. Pick success metrics (10 min)
- Define 1–3 measurable outcomes. Prefer **leading** indicators (activation, completion, time-to-value) over **lagging** ones (revenue, retention) at the prototype stage.
- Reject vanity metrics (signups, pageviews) unless they connect to a business decision.
- Write the metric and its target in `prd.md § Success metrics`.

### Step 3. Cut scope (15 min)
- List everything the user mentioned. Mark 80% as **non-scope** for v1.
- Non-scope is the most important section of the PRD. Be ruthless. "We can add it later" is the most common lie in product.
- Write the cut in `prd.md § Non-scope (v1)`.

### Step 4. User stories (15 min)
- Write 3–7 stories in the form: *As a [role], I want [action], so that [outcome]*.
- Each story must trace to a success metric. If it does not, kill it or move it to non-scope.
- For each story, list 1 acceptance criterion in plain language.

### Step 5. Risks and dependencies (10 min)
- Identify 3–5 risks (technical, market, dependency). For each, write a one-line mitigation.
- Dependencies that block the build (a paid API, a third-party service) go in `state.gaps[]`.

### Step 6. Sync (5 min, optional)
- Linear/Jira MCP: create one issue per story, link to PRD.
- Notion MCP: mirror `prd.md` to a Notion page.
- Neither available → commit `prd.md` to the repo and call it done.

### Step 7. Sign-off
- Show the user the full `prd.md`.
- Use `AskUserQuestion`: **Approve / Extend / Cut**. Only "Approve" advances the workflow.

## Gate

Before advancing to phase 2, all must be true:

- [ ] `prd.md` exists at project root
- [ ] `state.artifacts["prd.md"].status == "approved"`
- [ ] At least 1 success metric with a numeric target
- [ ] Non-scope is explicit (not just an empty list)
- [ ] At least 3 user stories, each with an acceptance criterion
- [ ] At least 1 risk with a mitigation

If any box is unchecked, the orchestrator must ask the user whether to extend the phase or hard-skip (and log a `decisions[]` entry if they skip).

## Artifact template: `prd.md`

```markdown
# PRD: <Product Name>

## Problem
<one paragraph: who hurts, how, how often>

## Users
- Primary: <role, context, what they are trying to do>
- Secondary: <role, context>

## Success metrics
- <metric>: <target> by <date>
- <metric>: <target> by <date>

## Scope (v1)
- <capability, one line>

## Non-scope (v1)
- <capability, one line — what we explicitly are NOT building>
- <capability, one line>

## User stories
1. As a <role>, I want <action>, so that <outcome>.
   - AC: <plain language acceptance criterion>
2. ...

## Risks
- R1: <risk> → mitigation: <one line>
- R2: ...

## Open questions
- <anything that blocks the build but is not yet answerable>
```

## Common pitfalls

- **Skipping non-scope.** Non-scope is not optional. It is the contract that protects phase 2 from scope creep.
- **Vague metrics.** "Make users happy" is not a metric. "Activate 30% of signups within 7 days" is.
- **Story creep during build.** When phase 3 finds a new story, write it to `prd.md § Out-of-scope-but-discovered`, do not silently add to scope.
- **Resolving open questions later.** Open questions at sign-off become blockers at deploy. Resolve them now or move to non-scope.
