---
name: proto-spec-ui
description: "Prototype or review spec screens in the @protohq/cli gallery. Apply feedback across screens or implement an approved prototype."
---

# Prototype a spec's UI

The prototype is where Pedro decides what the product looks like, and the implementation must match it:
"igual OU melhor, nunca pior". The usual failure is a first round of basic screens that Pedro rejects, followed by
him repeating the same corrections over and over:
- "alguns stats em cima e tabela em tudo, básico e clichê"
- the layout is cramped
- components are hand-made when the app already has them
- the gallery is a mess

Follow the project's `AGENTS.md` and `docs/design/prototyping.md` when present.
For CLI operations, use the `proto` skill if available. Otherwise, check the project scripts and installed CLI help.

## Choose the requested outcome

- **Review.** Inspect the requested screens and states against the spec and visual requirements. Report defects with evidence.
  A review alone requires no edits, persistent server, commit, or approval.
- **One comment.** Use `proto-apply-comments` when available. Otherwise, use the project's comment workflow.
  Check for the same pattern elsewhere. Respect the requested scope.
- **Comment round.** Apply the feedback to all affected screens in scope.
  Verify each change at the original viewport and theme. Name affected screens in the reply.
  Update the spec, `_uiux.md`, and relevant ADRs or question list for approved behavior changes within scope.
  Reply with evidence and resolve threads only when authorized. Pedro owns approval.
- **New prototype.** Follow the gallery procedure below. For a partial change, reuse existing research and verify affected states and flows.
- **Implementation.** Use the approved prototype and resolved comments as the contract. Follow [Parity](#parity).

## Gallery procedure

1. **Map the screens.** Read the spec, `_uiux.md`, roles, and available data.
   List routes and settings sections in order of use.
   Reserve `Q1 - a)` questions for unresolved product choices. Explain why each choice matters and mark the recommended option first.
2. **Research the design.** Identify the question each screen answers.
   Map each information shape to a component, its source path, and a visual reference.
   Compare mature sibling modules, the design system, and relevant external references.
   Use the information shapes in `references/visual-bar.md`.
3. **Build a reference.** Start with the shell, home or cockpit, and main list when applicable.
   Compare them with the sibling screens before extending the pattern.
4. **Build the remaining screens.** Work directly unless the task authorizes delegation.
   For parallel work, use `references/orchestration.md` for research, file ownership, and checks.
5. **Verify the gallery.** Complete [Visual QA](#visual-qa) before presentation. Correct defects and recheck affected states.
6. **Present the live gallery.** Reuse the project server or start it on the documented port.
   Verify availability and send direct links for each screen and state. Keep it available during live review.
   Present the most visible screens first. Omit placeholders.
7. **Separate delivery from approval.** Report the verified draft as ready for review. Only Pedro can approve it.
   Commit only after Pedro approves the work and authorizes the commit.
   If the gallery records a commit, verify that it matches the approved draft before recording Pedro's explicit approval.

## Gallery structure

- **One entry per real screen.** A screen is something the user navigates to.
  - Dialogs, drawers, popovers, pickers, ⌘K, shortcut panels and confirmations are states of the screen where they
    open, rendered over the full screen.
  - Atoms, fixtures, data and shared kits live in a folder with no `index.proto.tsx`.
  - Never put a whole module into one prototype as states (one campanhas prototype had 114 states).
- **Name screens by order of use.** Slugs follow `<spec>-NN-<screen>` in that order. The title is only the screen
  name, since the gallery already groups by spec. `route` is the real route. Declare `roles`.
- **6–14 states per screen.** The first is the normal, populated screen. Labels describe what the reviewer sees,
  in the product's language. Cover empty, loading, error, permission/role, long content and volume. Data scenarios
  can live in a scenario control instead of multiplying states.
- **No `proposta-*` alternatives** unless Pedro asks or hesitates. When he does, put labelled variations (A/B/C)
  side by side with stress data.
- **Real chrome.** Every state renders inside the module's real chrome (rail, sidebar, header, dock), not as a loose
  component.
- **Flows connect the screens**, and every state belongs to some journey.

## Visual bar

Use `references/visual-bar.md` for the first draft. Reuse the applicable sections during QA.

- **Shape follows information.** "KPI strip + table" is never a default layout.
  - A count with a limit is a meter. A split is a distribution bar. A series is a chart with comparison. A queue is
    a forecast with its limit line. A history is a timeline. A hierarchy is a tree. A flow is a graph.
  - Every number carries context. A new module gets a home or cockpit with data.
- **Product components first.** Reuse existing components. Change a production prop, slot, or container only within the authorized scope.
- **Roomy, calm, consistent.** Use one spacing scale, real padding and rows that breathe. Never shrink type to fit.
  - One surface per area, never card inside card.
  - Neutral by default; color only means something. Selection is neutral gray, never green.
  - Attention marks with a small icon and sort order, never a red row.
- **Equal effort on every screen**, settings and structure screens included.
- **Built for scale and real data:** volume states, realistic and consistent fixtures, real avatar photos, real
  catalogs.
- **Interactions work** when clicked, not just when they render.

## Visual QA

For a full prototype, the person or agent responsible for integration runs these checks.
For a focused review or change, check the affected states and interactions.

- **Viewports.** Capture each state at Pedro's review viewports: 1396×693 dark first, then 1440×900, ≥2084 wide
  and 390 mobile, in light and dark.
- **Open every image.** A capture that comes back stale or unchanged is a failure, not a pass.
- **Click every flow.** Continue, back, tabs, open and close, expand and collapse, scroll to the end, keyboard and
  Esc.
- **Zero console errors.** Look for truncation, overflow, overlap, missing thousand separators, numbers that
  disagree across screens, and a selected state that is barely different from unselected.
- **Side-by-side gate.** Each screen is compared with the sibling module's capture.
  - "No padrão do produto" is a claim that needs that comparison.
  - Count imports from the product kit (page, panel, table, KPI, charts). If a screen has zero, block it.
- **Final checks.** Run `proto check`, flow coverage, typecheck, lint, format, doctor, and build once for the complete prototype.
  Follow the project’s required gates. Reserve additional integration checks for changes that affect production behavior.

## Parity

The approved prototype is the frontend contract:

- **Production components.** New charts, pagers and tables are born as data-agnostic production components, so the
  implementation reuses them.
- **Real routes and view models.** They must produce every state the prototype shows: privacy modes, never-published
  entities, real catalogs, role limits.
- **Port every resolved comment.** Each comment resolved in the prototype must hold on the real screen. Check them
  one by one.
- **Parity review.** Compare each prototype state with the real screen fed by real data, not only the components.
- **The PR.** It carries before/after screenshots in light and dark, updated to the final version.

## References

- `references/visual-bar.md` for the first draft, visual QA, or the specific pattern in a comment.
- `references/orchestration.md`: when orchestrating workers. Covers research subagents, lane briefs, the gate split
  and comment rounds with several workers.
- The project’s `docs/design/prototyping.md` for sibling modules, the component kit, and local constraints during research.
- `references/projects.md`: when the repo is CompozyOS (component names, vocabulary, avatar and shell patterns).
