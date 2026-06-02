# Phase 5: Deploy

## Goal

From merged PR to live production with health checks, monitoring, scheduled jobs, and a rollback path that has actually been rehearsed. **Deploy is not done when the URL returns 200. It is done when the system has been watched for 24 hours without intervention.**

## Tool selection

1. Re-run `scripts/detect-tools.sh`.
2. Pick the path per tool:

| Need | MCP path | Fallback path |
|------|----------|---------------|
| CI/CD pipeline | GitHub Actions (via GitHub MCP) if `github_actions: true` | `.github/workflows/deploy.yml` template + `gh workflow run` |
| Container build | Docker MCP if `docker: true` | Manual `docker build` + push to registry |
| Deploy to target | `vercel` / `netlify` / `kubectl` CLI if present | `gh workflow run` triggers the deploy job |
| Scheduled jobs | `CronCreate` / `ScheduleWakeup` native tools | system cron (`crontab -e`) |
| Release reaction | `check` skill (release mode) | manual release notes + tag |
| Postmortem / runbook | `kami` skill | `write` skill |

3. Record the path in `.ship-state.json` under `paths_taken.deploy`.

## Playbook

### Step 1. CI/CD pipeline (30 min)
- If GitHub Actions is available, create `.github/workflows/deploy.yml` with three jobs: lint-and-typecheck, test, deploy.
- The deploy job must be **gated on the test job passing**. Manual approval is fine for the first few deploys; do not leave it manual forever.
- If GitHub Actions is not available, write a `deploy.md` runbook with the exact commands in order, and tag it in the repo so anyone can find it.

### Step 2. Build the image (15 min)
- If using Docker: write a minimal `Dockerfile` (multi-stage if needed) and a `.dockerignore`. Build locally first to catch issues.
- If not using Docker: build the framework's production output (`next build`, `python -m build`, etc.) and document the artifact path.

### Step 3. Push to registry (5 min)
- Tag with both `<sha>` and `latest`. The `<sha>` tag is what rollback uses; `latest` is what the next deploy updates.
- Verify the image is in the registry before triggering the deploy.

### Step 4. Deploy to target (10 min)
- Trigger the deploy. For Vercel: `vercel --prod`. For k8s: `kubectl apply -k` or `kubectl set image`.
- Do **not** watch the deploy from the terminal and "feel" when it is done. Wait for the health check to return 200 twice (two consecutive probes, not one).

### Step 5. Smoke test on production (10 min)
- Hit the public URL with a real browser (or Playwright if available). Run the same happy-path e2e against production.
- If a flow that worked in staging fails in production, that is a **block**, not a bug. Roll back first, debug second.

### Step 6. Monitoring + alerts (20 min)
- Pick a monitoring surface (Vercel Analytics, Datadog, Sentry, an uptime checker, whatever the project already uses).
- Wire at least: error rate, p95 latency, deploy event, and a synthetic health check that pings every 5 minutes.
- Record the dashboard URL in `state.artifacts.monitor_url`.

### Step 7. Scheduled jobs (15 min)
- Use `CronCreate` / `ScheduleWakeup` (or system cron as fallback) for:
  - Database backup (frequency depends on data change rate; default nightly)
  - Log rotation / cleanup
  - Health check ping (defense in depth, in case the main monitor fails)
- List each job in `state.scheduled_jobs[]` with its schedule and what it protects against.

### Step 8. Rollback rehearsal (10 min)
- Do an actual rollback. Not "I know how to do it". Actually roll back to the previous `<sha>`, verify the health check, then redeploy the new one.
- If the rehearsal reveals a gap (e.g., the previous image was not pushed), fix it now, not during an incident.

### Step 9. Release notes + tag
- Use `write` to produce release notes: what changed, what to watch, who to contact.
- Tag the commit. The tag is what `git revert <tag>` or your platform's "rollback to version" uses.

### Step 10. Run `check` skill (release mode)
- After deploy, run `check` to triage: any open issues from this release, any quick follow-ups to file as new work.

### Step 11. Watch for 24 hours
- Check the monitor at 1h, 4h, and 24h. Log any anomaly in `state.risks[]`.
- After 24h, set `phase_name = "done"`. Do not delete `.ship-state.json` — it is the project's release record.

## Gate

Before marking this phase done, all must be true:

- [ ] `state.artifacts.deploy_url.status == "approved"` (URL is live and returns 200)
- [ ] `state.artifacts.monitor_url.status == "approved"` (dashboard is accessible)
- [ ] At least one scheduled job is in place (DB backup OR health ping)
- [ ] Rollback has been rehearsed at least once in this environment
- [ ] Release notes are published (tag, CHANGELOG, or Notion/Linear update)
- [ ] `check` skill ran in release mode and produced a follow-up list (or explicitly noted "no follow-ups")

If the user tries to declare "done" without a rehearsed rollback, refuse. Log the refusal as a `decisions[]` entry.

## Artifact template: release notes (in `CHANGELOG.md` or as a tag description)

```markdown
# Release: <version> — <date>

## What changed
- <user-visible change 1>
- <user-visible change 2>

## What to watch
- <metric or log line that might spike>
- <known edge case from the test report>

## Rollback
- Tag: <previous-tag>
- Command: <exact command to roll back>

## Contact
- Owner: <name>
- On-call: <name or rotation>
```

## Common pitfalls

- **"It deployed, we're done."** A successful deploy is the start, not the end. The 24h watch is where most production issues surface.
- **No rehearsed rollback.** "I know how to roll back" is not a rollback. If you have not done it, you do not know it works under pressure.
- **Monitoring that no one checks.** A dashboard nobody opens is the same as no monitoring. The 1h/4h/24h schedule is the contract.
- **Scheduled jobs that no one owns.** A backup that fails silently for six months is worse than no backup. Each `state.scheduled_jobs[]` entry needs a named owner.
- **Skipping the release notes.** The next on-call engineer will read them at 2am. Write for them, not for the launch announcement.
- **One deploy per day maximum.** If you find yourself wanting to deploy three times in an hour, the test phase failed, not the deploy phase. Stop, fix the tests, redeploy.
