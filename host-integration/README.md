# Optional host integration (Tier B)

These files are **not** required for the plugin tab, lane runner, or collapse → `session.activate` (handled inside `schrodingers-box.tsx`).

Add them only if you want:

- Right-click / message menu → **Fork into Schrödinger's Box**
- Correct live session id after `session.info` (upstream pitfall)

## 1. `useStream.ts`

After `session.info`, **do not** call `setSid(si.session_id)` — that value is often the DB key, not the live gateway id. Only update `info` state.

Reference: your fork’s `src/app/useStream.ts` (committed fix).

## 2. `app.tsx` — `forkSchrodinger`

Copy the `forkSchrodinger` callback from the reference `host-integration/forkSchrodinger.snippet.ts` (or from a known-good `app.tsx` in this repo’s `herm-ui/src/app.tsx`).

Wire it in `openMessage` / message actions modal.

## 3. `MessageItem.tsx` + `dialogs/message.tsx`

- Assistant/user messages: context menu on right-click (and optionally left) per `herm-plugins` skill.
- Menu entry calls `forkSchrodinger(message)`.

See also [`CHAT-SUBMIT-PARITY.md`](CHAT-SUBMIT-PARITY.md) for composer busy-state / green Ready gap (herm host, not plugin).

## After `git pull` on liftaris/herm

Re-apply Tier B hunks; Tier A plugin files can be reinstalled with `scripts/install-to-herm.*` without touching host files.