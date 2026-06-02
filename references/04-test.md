# Phase 4: Test

## Goal

From an open PR to a release candidate: full test coverage, visual regression, API regression, and a `test-report.md` the user can sign off. Phase 4 owns the answer to "is this safe to ship?".

## Tool selection

1. Re-run `scripts/detect-tools.sh`.
2. Pick the path per tool:

| Need | MCP path | Fallback path |
|------|----------|---------------|
| E2E browser tests | Playwright MCP if `playwright: true` | `npx playwright` CLI; if neither, `curl` smoke scripts |
| API collection | Postman MCP if `postman: true` | Bruno CLI (`bru`) if present, else `curl` regression scripts |
| Test runner | `npx vitest` / `npx jest` / `pytest` (whichever the project uses) | unchanged |
| Visual regression | Playwright `toHaveScreenshot()` | Manual screenshot diff via `screencapture` |
| Debug failures | `hunt` skill | `code-review` skill |
| Polish test report prose | `write` skill | direct edit |

3. Record the path in `.ship-state.json` under `paths_taken.test`.

## Playbook

### Step 1. Unit tests for business logic (60–90 min)
- Cover the risk-bearing paths: validation, auth, payment, state transitions, error handling.
- Do **not** test trivial getters or framework code. The point is to find bugs a refactor would miss.
- Target: 80% line coverage on `lib/` and `db/`, not on UI code (UI coverage is checked by e2e).

### Step 2. E2E tests for happy + sad paths (60–120 min)
- For each key flow in `design-spec.md § Key flows`, write one happy-path e2e and one error-path e2e.
- Happy: what success looks like. Error: what happens when the user does it wrong.
- Run on a clean dev server. If you cannot reproduce a green run from scratch, the test is not real.

### Step 3. Visual regression (30 min)
- Pick the 3–5 most-seen screens. Take baseline screenshots in `tests/visual/baseline/`.
- Compare new screenshots against baseline. Diff > 1% on a known surface = either a regression or a planned visual change. Either way, decide explicitly, do not ignore.
- Update baseline only with a written note in the commit message.

### Step 4. API regression (30 min, if applicable)
- For each public endpoint, run the collection (Postman MCP / Bruno / `curl`).
- Check status code, schema, headers, error body.
- Lock down: do not let an endpoint silently change response shape.

### Step 5. Build `test-report.md`
- Use the template below. Include: pass/fail counts, link to test logs, visual diff summary, API diff summary, list of skipped tests and why.

### Step 6. Sign-off
- Show the user the test report + the green test logs.
- Use `AskUserQuestion`: **Approve / Block on X / Cut scope**. Only "Approve" advances to phase 5.

### Step 7. If anything is red
- Route the failure to `hunt` for root cause.
- Do **not** re-run to "see if it passes this time". A flaky test is a bug; fix or quarantine with a date.

## Gate

Before advancing to phase 5, all must be true:

- [ ] `test-report.md` exists and is approved
- [ ] All unit tests green (or explicitly quarantined with a date)
- [ ] All e2e tests green from a clean run
- [ ] Visual regression either clean or explicitly accepted with a diff note
- [ ] API regression either clean or explicitly accepted with a schema note
- [ ] PR is **merged** (phase 4 ends at merge, not at "ready to merge")

If any box is unchecked, refuse to advance. If the user forces a skip, log a `decisions[]` entry with the unmitigated risk.

## Artifact template: `test-report.md`

```markdown
# Test Report: <Release Tag or PR URL>

## Summary
- Date: <date>
- Branch / commit: <sha>
- Result: PASS / PASS-WITH-WAIVERS / BLOCK

## Unit tests
- Framework: <vitest | jest | pytest>
- Suites: N
- Tests: N (passed: N, failed: N, skipped: N)
- Coverage: <% statements, % branches on lib/ and db/>
- Log: <path to log or CI URL>

## E2E tests
- Tool: <playwright | curl>
- Scenarios: <list>
- Result: passed: N / failed: N
- Log: <path or URL>

## Visual regression
- Screens covered: <list>
- Diffs: <% or "clean">
- Accepted diffs: <list with reason>

## API regression
- Endpoints covered: N / N
- Schema changes: <list with rationale>
- Accepted breaks: <none | list>

## Waivers (tests deliberately skipped or accepted-as-failing)
- <id>: <what is waived, why, when it will be fixed>

## Known issues
- <issue>: <severity, mitigation, who owns>
```

## Common pitfalls

- **Testing the framework, not the code.** "Does `useState` work" is not a test. "Does our form validation reject an empty email" is.
- **E2E without a clean run.** If your e2e depends on leftover state from a previous run, it is not e2e. Reset DB and storage before every run.
- **Visual diffs on every commit.** Visual regression is for **planned** visual changes. If you re-baseline on every PR, you have a noise problem, not a regression problem.
- **Skipping the test report.** "Tests pass" is not a report. The report is what you can hand to a stakeholder who has never seen the code.
- **Treating red as a deploy blocker without triage.** Red is a signal. Some reds are "expected, fix in next sprint" and should be waivered with a date. Some reds are "do not ship" and should block. Decide explicitly, not implicitly.
