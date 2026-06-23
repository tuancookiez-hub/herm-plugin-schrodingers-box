# Collapse → Chat (host integration)

## Contract

1. User picks a lane in compare phase → plugin writes to `.schrodinger/active.json`:
   - `activate_session_id`: **live** `session_id` from `session.branch` (PATH A/B lane)
   - `phase`: `merged` (optional metadata)
2. **Herm `app.tsx`** polls `active.json` (~500ms), clears `activate_session_id`, calls **`activateSession(target)`**.
3. `activateSession` runs `session.activate` on the gateway **and** `dispatch({ kind: "load.live", messages })` so Chat shows history **including the new user prompt + assistant reply** from the chosen branch.

The plugin **must not** call `session.activate` directly for collapse. No new gateway RPC is required.

## Why

Raw `session.activate` updates the gateway’s active session but leaves the TUI turn state stale. Only the host’s `activateSession` path reloads the transcript.

## Reference (tuanc herm fork)

Look for `schrodingerActivateBusy` + `useEffect` polling `activate_session_id` in `src/app.tsx` (after `activateSession` is defined).

Plugin side: `mergeFocused()` only writes `activate_session_id`; plugin `boxTick` handles `open_tab` navigation only.

## Tier

This is **required for correct collapse UX**, not optional. Documented as Tier B in [INSTALL.md](../INSTALL.md).

See also [handoff.md](../handoff.md) § Key technical decisions #2.