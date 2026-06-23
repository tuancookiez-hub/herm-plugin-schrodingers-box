# Install tiers (authoritative)

**Use [README.md](./README.md)** for clone → install script → build.

## Tier A — plugin only

Copy `plugin/` + utils via `scripts/install-to-herm.*`, register in `internal.ts`, `bun run build`.

**You get:** Schrödinger's Box tab, parallel lanes, streaming, `.schrodinger/` on disk, plugin writes `activate_session_id` on collapse.

**You do *not* get (without Tier B):**

| Missing | Why |
|---------|-----|
| Right-click **Fork into Schrödinger's Box** | Needs `forkSchrodinger` in `app.tsx` + message menu |
| Chat shows full transcript after collapse | Plugin must **not** call `session.activate` alone — **`app.tsx` must poll `active.json` and call `activateSession`** (`load.live`) |
| Reliable `prompt.submit` after fork | Needs `useStream.ts` guard (no `setSid` from DB `session.info`) |
| Ink-style composer busy on Enter | Host `app.tsx` / `turnReducer` — see [CHAT-SUBMIT-PARITY.md](./host-integration/CHAT-SUBMIT-PARITY.md) |

## Tier B — full UX (recommended)

Apply everything in [`host-integration/`](./host-integration/README.md):

1. `useStream.ts` — live session id guard  
2. `app.tsx` — `forkSchrodinger` + **`activate_session_id` poll → `activateSession`**  
3. `MessageItem.tsx` + `dialogs/message.tsx` — fork menu  
4. Optional: chat submit parity hunks from [CHAT-SUBMIT-PARITY.md](./host-integration/CHAT-SUBMIT-PARITY.md)

Reference implementation: **tuancookiez-hub/herm** branch `feat/sidebar-improvements` (commits `b5f5ea2`, `154d535`).

## Regression to avoid

Do **not** remove the host activate poll and rely on the plugin calling `api.client.request("session.activate")` only. That switches the gateway session but **does not refresh Chat** — you will only see pre-fork messages. This regressed briefly in `94cf100` (perf commit).

## Herm / gateway

- Hermes `hermes update` does **not** remove this TS plugin.  
- Re-run install script after `git pull` on liftaris/herm.  
- Re-apply Tier B after upstream merges.