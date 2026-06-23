# Optional host integration (Tier B)

Tier A (`plugin/` only) is **not** sufficient for production use. Apply Tier B for fork menu, session-id safety, and **collapse transcript reload**.

## Required for correct collapse

See **[COLLAPSE-ACTIVATE.md](COLLAPSE-ACTIVATE.md)** — plugin writes `activate_session_id`; **`app.tsx` polls and calls `activateSession`**. Do not let the plugin call `session.activate` alone.

## 1. `useStream.ts`

After `session.info`, **do not** call `setSid(si.session_id)` — that value is often the DB key, not the live gateway id. Only update `info` state.

Reference: tuancookiez-hub/herm `src/app/useStream.ts`.

## 2. `app.tsx` — `forkSchrodinger` + activate poll

- **`forkSchrodinger`**: branch twice, write `manifest.json` + `active.json`, set `open_tab: true`.
- **Activate poll**: `useEffect` on `active.json` → `activate_session_id` → `activateSession` → clear field.

Copy from a known-good `app.tsx` on `feat/sidebar-improvements`, not from stale `herm-ui/` in this repo.

Wire fork in `openMessage` / message actions modal.

## 3. `MessageItem.tsx` + `dialogs/message.tsx`

- Right-click context menu on user/assistant messages.
- **Fork into Schrödinger's Box** on assistant messages → `forkSchrodinger(message)`.

Reference files in this directory are snippets only — diff against your herm fork.

## Chat composer (optional)

[CHAT-SUBMIT-PARITY.md](CHAT-SUBMIT-PARITY.md) — green ● Ready gap; host `app.tsx` + `turnReducer`, not plugin.

## After `git pull` on liftaris/herm

1. Re-run `scripts/install-to-herm.*` (Tier A files).  
2. Re-apply Tier B hunks; verify activate poll still present.  
3. `bun run build`.