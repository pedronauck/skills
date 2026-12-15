# Orchestrating a spec prototype

Use these instructions for authorized delegation. The conductor owns integration, visual QA, and presentation.

## Models and effort

- Use the model and effort Pedro names, per agent, and confirm it in the session status. If a pass
  ran at a different effort, say so.
- When Pedro names no model, follow the host and project defaults. Respect runtime availability and permission limits.

## Research

- For a new design, split independent research by area when parallel work is authorized.
  Prioritize sibling modules, the project’s component catalog, and any references Pedro names.
  Use external examples from Inspo, Savee, or Dribbble when a design question remains.
- Capture the real sibling screens and keep them for the side-by-side gate.
- Read every reference image yourself. Treat it as the bar for craft and richness, not as a layout
  to copy.
- Each subagent returns decisions, not links: "screen → component → why → path or URL →
  screenshot". For external references, add the top ideas worth stealing per component.
- When Pedro requests a choice, use Proto References boards and the authorized gallery workflow.
  Use `proto refs push <manifest>` for one board per category and `proto refs answers <board>` for his choices.
  Never answer a board for him.
- Share the visualization map with each lane. Reuse existing research or the spec's `_uiux.md`.
  Flag conflicts with approved design decisions before changing the spec.

## Lanes

- **Split.** One base lane first builds the shared runtime: shell, fixtures, scenario control and
  kit. Then one lane per group of screens. Each lane owns disjoint files, with no lane-prefixed
  file soup inside a single draft.
- **The first deliverable is the reference.** Shell, home or cockpit and the main list. Compare
  them side by side with the sibling module and fix them, then release the other lanes.
- **Every lane brief contains:**
  - Pedro's directions quoted literally;
  - the screens it owns, with the visualization map;
  - the component inventory to reuse, with paths;
  - the gallery-structure rules from `SKILL.md`;
  - the viewport and theme to judge by;
  - "Done = these states render in both themes and `proto check` is clean".
- State which production files each worker may edit. Limit authorized changes to the necessary prop, slot, or container.
- **Workers run only `proto check --json` and `proto flow coverage --json`.** No lint, test,
  build, doctor, `proto dev`, screenshots, `bun install` or the repo's `verify`. They don't commit.
  Pedro has asked "porque ele tá rodando lint e test se eu falei pra só rodar no final?" more than
  once.
- **The conductor integrates and runs the final gates once.** Those are `proto check`, typecheck,
  lint, format, doctor and build. Then the conductor captures and opens every state and sends
  defects back as a second round before Pedro sees anything.
- Respect the host’s active worker limit. Queue remaining work or finish it directly.
  Reassign unfinished work only after the previous worker stops.

## Independent review

Use an independent reviewer when the request or project requires one and delegation is authorized.
Compare screenshots with sibling captures, the visual requirements, and Pedro’s standing comments.
Correct unreadable columns, truncated names, and broken states before presentation.

## Showing Pedro

- Start the gallery on the project's documented port, in a visible terminal. Never start a second
  gallery on a port already serving him. Workers use the shared gallery.
- Send direct links per screen and state. Answer "em que pé?" with what is already live.
- If an agent is still editing the same worktree, warn that the gallery will change under him and
  that comments he makes now still count.

## Comment rounds

- Read open threads with `proto comments list --json`. Use `--status resolved` for history.
  Use `proto-apply-comments` when available or follow the project’s comment workflow.
- Split independent changes by screen with disjoint file ownership. Check the pattern across all affected screens in scope.
- Workers do not use the comments CLI. The conductor verifies the viewport and theme before any authorized reply or resolution.
  Include a screenshot with the reply.
- After the round, report which comments became spec changes, and ask any open product question in
  `Q1 - a)` form.
- Pedro owns approval. Follow the [gallery procedure](../SKILL.md#gallery-procedure) for commit authorization and approval records.

## Handoff to implementation

- The implementation brief cites the draft as the source of parity and lists every state and every
  resolved comment.
- Implementation lanes reuse the prototype's components (they were born as production components)
  and confirm on the real route with real data that each state appears.
- Compare the prototype and real screen state by state. Resolve high-severity differences before claiming parity.
- Every UI capability gets its API or MCP twin and role checks when the project requires it.
- The PR carries before/after screenshots in light and dark, regenerated after the last fix.
