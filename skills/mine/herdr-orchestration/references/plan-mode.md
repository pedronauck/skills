# Plan Mode Launch & Acceptance (Claude Code & Codex)

Use plan mode only for an explicit request or `--plan-mode`.
Use one named tab per worker. Keep the caller's workspace and focus.
Follow [Track workers](../SKILL.md#track-workers) for all waits, including `agent prompt --wait`.

## Contents

- Shared rules (both TUIs)
- Claude Code: launch in plan mode
- Claude Code: accept the plan
- Codex: launch and enter Plan mode
- Codex: accept the plan
- Watch plan mode & answer questions
- Hands-off monitoring & completion

## Shared rules (both TUIs)

- For a plan-only request, return the plan. Do not select an implementation option.
- Start implementation only when the user authorized it and all required approvals apply.
  Keep the worker within the host and project permissions.
- TUI strings (status lines, acceptance menus, option labels) are
  build-specific. Verify them with `agent read` on first use against the
  installed version (`rtk claude --version` / `rtk codex --version`). If a
  newer build renames a mode or menu, adapt the keys/labels before relying on
  the flow rather than failing mid-loop.
- Submit inside a running TUI per the parent skill's *Sending prompts to
  running TUIs* rule: `agent prompt` submits text plus Enter atomically; a
  trailing `\n` alone never submits.
- Detect menus and questions two ways, semantic first: `agent wait <name>
  --until blocked` fires when the worker stops for input;
  `pane wait-output <pane_id> --match "<menu title>"` pins the exact menu. On
  either, `agent read <name> --source visible` before acting.
- Plan mode is interactive. The worker may ask clarifying questions before
  presenting a plan — answer them with the task context. Do not answer
  questions it did not ask.
- Review the plan before accepting: correctness, scope against the delegation
  packet's file claims, and no out-of-scope edits. Read with
  `agent read <name> --source recent-unwrapped --lines 200` if the plan is
  longer than one screen.
- **After acceptance, do not interrupt.** From the moment the plan is accepted
  until the worker reports done, only observe via read-only `agent read` and
  status waits. Send input only to answer a direct blocking question the
  worker surfaces or to handle a stop condition.

## Claude Code: launch in plan mode

Use `--permission-mode plan`. Pass the packet as one argument.

```bash
rtk herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$PWD" \
  --label "opus: fix loops (plan)" --no-focus

rtk herdr agent start fix-loops --kind claude --pane "$root_pane_id" -- \
  --permission-mode plan "$packet"
```

To launch without an initial prompt, drop the packet argument and submit with
`agent prompt` once `agent start` returns.

Confirm plan mode via `agent read <name> --source visible`: the input-box
status area must indicate plan mode (current builds show `plan mode on`). If a
session is already running outside plan mode, verify the next mode before using **shift+tab**.
Never select a mode that exceeds the worker's permissions.

```bash
rtk herdr agent send-keys fix-loops shift+tab
```

## Claude Code: accept the plan

When the worker finishes planning it presents an acceptance menu (current
builds title it `Would you like to proceed?`), typically:

```
> 1. Yes, and auto-accept edits
  2. Yes, and manually approve edits
  3. No, keep planning
```

Use the `blocked` status or match the menu title with `pane wait-output`.
Review the plan. Select the option that preserves the authorized edit permissions.
Use auto-accept only when the current policy and authorization permit automatic edits.
Move with `agent send-keys <name> down` or `up`. Confirm the highlighted option before pressing Enter.

```bash
rtk herdr agent send-keys fix-loops enter
```

Confirm via `agent read` that plan mode is off and the worker is working. To
reject and keep planning, select the "keep planning" option and send feedback
via `agent prompt`.

## Codex: launch and enter Plan mode

Codex has no CLI flag for plan mode — it is entered inside the TUI with
**shift+tab**. Because of that, do **not** pass the packet as launch argv (the
session would start working in the default mode before the switch). Launch
bare into its named tab, enter Plan mode, then submit the packet:

```bash
rtk herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$PWD" \
  --label "codex: audit auth (plan)" --no-focus

rtk herdr agent start audit-auth --kind codex --pane "$root_pane_id"
```

`agent start` returns only once the TUI is ready for input. Then enter Plan
mode:

```bash
rtk herdr agent send-keys audit-auth shift+tab
```

`agent read` again — the bottom status line must read **`Plan mode`**. If it
does not, send shift+tab again and re-check (the key cycles modes). Do not
submit the packet until `Plan mode` is confirmed. Then submit:

```bash
rtk herdr agent prompt audit-auth "$packet" --wait --timeout 300000
```

## Codex: accept the plan

When the worker presents the menu:

```
Implement this plan?
> 1. Yes, implement this plan          Switch to Default and start coding.
  2. Yes, clear context and implement  Fresh thread.
  3. No, stay in Plan mode             Continue planning with the model.
```

Use the `blocked` status or match the menu title with `pane wait-output`.
For authorized implementation, review the plan. Confirm that the highlighted option preserves the investigation context and permissions before pressing Enter.

```bash
rtk herdr agent send-keys audit-auth enter
```

Confirm the status line no longer shows `Plan mode` and the worker is
`Working`. To reject, select option 3 and send feedback via `agent prompt`.

## Watch plan mode & answer questions

Use the supervised `agent wait <name> --until blocked` command for questions and menus.
Answer direct questions with `agent prompt` using the delegation packet.
Update the state registry: `planning` while investigating, `plan-review` when
the acceptance menu appears, `plan-accepted` once accepted.

## Hands-off monitoring & completion

After acceptance, use the same supervision rules until the worker reports `done` or `blocked`.
For `blocked`, inspect the screen. Answer only the blocking question within your authority.
Report any stop condition. Follow the parent skill to verify results and retire the worker.
