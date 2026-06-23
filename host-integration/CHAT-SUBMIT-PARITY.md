# Chat submit / composer busy state (herm host)

The plugin does **not** control the Chat tab footer (green ● Ready vs yellow reasoning).
That lives in **herm** `src/app.tsx` + `src/app/turnReducer.ts`.

## What upstream does (verified against source)

| Host | On Enter | Composer busy until… |
|------|----------|----------------------|
| **Hermes `ui-tui`** (`hermes-agent/ui-tui/src/app/useSubmission.ts`) | User bubble + `busy: true` **immediately**, then `prompt.submit` | Gateway turn ends (`message.complete` / error) |
| **liftaris/herm** (`origin/main:src/app.tsx`) | User bubble only after **`prompt.submit` resolves**; `streaming` only on gateway `message.start` | Same — can show **Ready** for seconds between submit and `message.start` |
| **tuancookiez-hub/herm** (this integration) | Optimistic user + `message.start` + `outbound` / `composerBusy`; stale `message.complete` ignored while awaiting assistant | Matches Ink parity |

## Bug class (green Ready gap)

After Enter, the gateway can emit a **stale `message.complete`** from the prior idle turn before the new turn’s `message.start`. Stock `turnReducer` sets `streaming: false` → Composer shows **Ready** even though the agent is starting (~3s until `reasoning…`).

**Fix (host, not plugin):**

1. `message.complete`: ignore **empty** completes when `streaming && !hasContent && !toolActive && last.role === "user"` (stale idle complete). Completes with `text` still finalize the turn.
2. `outbound` state + `composerBusy = turn.streaming || outbound` passed to `Composer` / `Chat`.
3. Optional: `thinking` reducer sets `streaming: true` (reasoning phase).

Regression tests: `test/turnReducer.test.ts` (“ignores stale message.complete…”, “thinking sets streaming true”).

## Plugin-only installs (cloned repo)

Installing **only** `plugin/` on stock **liftaris/herm** gives you:

- Gated `session.history` polls (tab + phase) — reduces background RPC load.
- **No** fix for the green Ready gap — users still need a herm fork with the host changes above, or wait for upstream to adopt Ink-style submit.

## Tier B reminder

Message-menu fork still requires `host-integration/` patches (`app.tsx`, `useStream.ts`, etc.). Re-apply after `git pull` on herm.