# Changelog

## [0.2.2] — 2026-06-24

### Docs (no plugin logic change)
- Authoritative [INSTALL.md](INSTALL.md) tier table; Tier B required for collapse transcript.
- [host-integration/COLLAPSE-ACTIVATE.md](host-integration/COLLAPSE-ACTIVATE.md) — `activate_session_id` → host `activateSession`.
- Updated handoff, README, host-integration README; note `94cf100` activate-poll regression.
- `herm-ui/` marked legacy; not part of published package.

## [0.2.1] — 2026-06-24

### Plugin + host
- Configure screen: forked message preview, fixed model cards, shared multiline prompt.
- Collapse: chosen lane session reloads in Chat with new assistant turn (host `activateSession`).

## [0.2.0] — 2026-06-24

### Plugin
- Sync `schrodingers-box.tsx` with herm fork: tab-gated `session.history` polls; plugin `open_tab` nav only (collapse activate is host poll).
- Reduces background gateway RPC when Chat tab is active and Schrödinger project exists.

### Docs
- `host-integration/CHAT-SUBMIT-PARITY.md` — green ● Ready gap is a **herm host** fix (Ink-style submit), not plugin-only.
- README: composer latency expectations for stock liftaris/herm vs fork.

### Herm fork (separate repo: tuancookiez-hub/herm)
- Chat submit parity with Hermes Ink: optimistic user bubble, `outbound`/`composerBusy`, ignore stale empty `message.complete`, `thinking` → streaming (`fbe234d` on `feat/sidebar-improvements`).

### Install
Unchanged flow: clone → `install-to-herm` → register in `internal.ts` → `bun run build`. **Tier B host patches required** for fork menu and collapse transcript — see INSTALL.md.

## [0.1.0] — initial public plugin

- Tier A plugin tab, lane runner, collapse, `.schrodinger/` contract, install scripts.