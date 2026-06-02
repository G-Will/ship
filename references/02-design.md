# Phase 2: Design

## Goal

Turn the approved PRD into a design surface the user can react to: a Figma file, a `.pen` file, or a markdown spec with screenshots. **Lock the tokens and key flows before any pixel work scales.**

## Tool selection

1. Re-run `scripts/detect-tools.sh`.
2. Pick the path per tool:

| Need | MCP path | Fallback path |
|------|----------|---------------|
| Canvas-based design | Pencil MCP (always available in this session; create or open a `.pen` file in the project) | Markdown spec with hand-linked screenshots |
| Figma import | Figma MCP if `figma: true` | Manual Figma export → images + spec |
| Visual generation | `design` skill (handles image prompts internally) | `frontend-design` skill for code-first UI |
| Quick interactive prototype | `show_widget` to render a single-HTML clickable demo | Figma prototype link |
| Polish design prose | (always) → invoke `write` | direct edit |

3. Record the path in `.ship-state.json` under `paths_taken.design`.
4. If the design needs a Figma source of truth and Figma MCP is absent, surface to the user: install or fall back to `.pen` only.

## Playbook

### Step 1. Open or create the design surface (5 min)
- Default: create a `.pen` file at `design/main.pen` using pencil MCP. This is the working canvas for phase 2 and a recoverable artifact for phase 3.
- If the user already has a Figma file with the team, open it via Figma MCP and treat it as read-mostly.

### Step 2. Inventory screens and states (10 min)
- For each story in `prd.md § User stories`, list the screens it touches.
- For each screen, list the states: empty / loading / error / success / edge.
- Output: `design-spec.md § Inventory` with a one-line description per screen.

### Step 3. Decide tokens (15 min)
- Color: one neutral scale (5–7 stops), one accent, semantic states (success / warning / error / info).
- Typography: one display family, one text family, a 5-step size scale.
- Spacing: a 4px or 8px base, 5–7 steps.
- Decide in `design-spec.md § Tokens`. Do not import a design system until a v1 ships without one.

### Step 4. Wireframe key flows (30 min)
- Wireframe the 1–3 flows that map to the most important user stories.
- One wireframe per screen. Low fidelity. Black-and-white boxes are fine.
- The wireframe is a contract with phase 3: if the wireframe is wrong, the build is wrong.

### Step 5. Visual pass (30–60 min)
- Use the `design` skill with the wireframe + tokens to produce the first visual.
- Iterate from screenshot feedback. Do not write code in this step.

### Step 6. Quick prototype for user click-through (15 min, optional)
- Use `show_widget` to render a single-HTML interactive demo of the most important flow.
- Better signal than screenshots for flows: clicking reveals what the user expected to happen.

### Step 7. Sign-off
- Show the user the `.pen` file (or Figma URL) + `design-spec.md`.
- Use `AskUserQuestion`: **Approve / Iterate / Cut**. Only "Approve" advances.

## Gate

Before advancing to phase 3, all must be true:

- [ ] `design-spec.md` exists with § Tokens, § Inventory, § Key flows
- [ ] A working canvas file exists: `.pen` path **or** Figma URL recorded in `state.artifacts`
- [ ] At least 1 key flow wireframed end-to-end
- [ ] Token system decided (no "TBD" placeholders)
- [ ] User has explicitly approved the visual direction

## Artifact template: `design-spec.md`

```markdown
# Design Spec: <Product Name>

## Canvas
- File: <path/to/main.pen or Figma URL>
- Last updated: <date>

## Tokens
### Color
- `--color-neutral-0` through `--color-neutral-9` (or named scale)
- `--color-accent`: <value>
- `--color-success`, `--color-warning`, `--color-error`, `--color-info`: <values>

### Typography
- Display: <family>
- Text: <family>
- Sizes: --text-xs ... --text-3xl

### Spacing
- Base: <4px | 8px>
- Steps: --space-1 ... --space-8

## Inventory
- /login: sign-in screen
- /dashboard: landing after auth
- /<screen>: <one line>
- (per screen, list states: empty / loading / error / success / edge)

## Key flows
1. <Flow name> — covers stories 1, 2
   - Steps: screen A → screen B → screen C
   - States covered: success, error
2. ...

## Out-of-scope (deferred from PRD)
- <what we are explicitly not designing yet>

## Open questions
- <anything that blocks the build, with a named owner>
```

## Common pitfalls

- **Designing all screens before locking tokens.** Tokens first, then wireframes, then visuals. Reverse order is wasted work.
- **No empty / error states.** Most reviews only catch the success state. The empty state is what users see first.
- **Figma without tokens.** If you import a Figma file, extract the tokens into `design-spec.md` so phase 3 can consume them in code.
- **Skipping the prototype.** A wireframe that "looks fine" often hides broken flows. One interactive demo is worth ten static frames.
- **Letting design outrun PRD.** A new screen that has no user story is a non-scope violation. Stop and write the story first.
