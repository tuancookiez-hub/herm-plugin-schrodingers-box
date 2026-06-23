# Handoff: Schrödinger's Box → Herm plugin

**Date**: 2026-06-24 (updated same day — docs + GitHub package)  
**Status**: Feature works end-to-end on **tuancookiez-hub/herm** (`feat/sidebar-improvements`). Published as [herm-plugin-schrodingers-box](https://github.com/tuancookiez-hub/herm-plugin-schrodingers-box) **v0.2.0+**. Tier B host hooks are **required** for collapse transcript reload — see [INSTALL.md](./INSTALL.md).

## What's done

Verified on the user's fork (not plugin-only clone):

- Right-click assistant message → **Fork into Schrödinger's Box**
- Two parallel branched sessions, model pickers, shared prompt on configure screen
- Both lanes stream; compare phase; Enter collapses into chosen branch
- **Chat shows chosen branch transcript including the new assistant turn** — requires `app.tsx` poll → `activateSession` ([COLLAPSE-ACTIVATE.md](./host-integration/COLLAPSE-ACTIVATE.md))
- Cross-session leak prevented (`owner_live_session_id` / `owner_process_pid`)
- On-disk: `.schrodinger/` (legacy `.multiverse/`)
- GitHub plugin repo + install scripts + host-integration docs

## Packaging (resolved)

| Path | Choice |
|------|--------|
| Distribution | Git repo `tuancookiez-hub/herm-plugin-schrodingers-box` |
| UX path | **Path B** — plugin + documented Tier B host patches ([INSTALL.md](./INSTALL.md)) |
| Tab name | **Schrödinger's Box** (kept) |
| Upstream PRs | Open — server-side patches still in user's `hermes-agent` checkout; not blocking the plugin repo |

**Do not claim Tier A alone “does collapse”.** A brief regression (`94cf100`) removed the host activate poll and moved raw `session.activate` into the plugin — Chat then showed only pre-fork history. Fixed again in herm `154d535`.

## Files at a glance

```
F:\HermesVision\SchrodingersBox\          # GitHub plugin project (this repo)
├── plugin/                               # Tier A — copy into herm src/
├── host-integration/                     # Tier B docs + snippet references
├── scripts/install-to-herm.*             # install Tier A
├── INSTALL.md                            # authoritative tier table
├── handoff.md                            # this file
└── herm-ui/                              # LEGACY snapshot — do not install (see herm-ui/README.md)

C:\Users\tuanc\src\                       # live herm fork
├── plugins/bundled/schrodingers-box.tsx
├── utils/schrodinger-{root,io}.ts
├── app.tsx                               # forkSchrodinger + activate_session_id poll
├── app/useStream.ts                      # no setSid from session.info DB key
└── app/turnReducer.ts                    # chat submit parity (optional upstream)
```

## Key technical decisions

1. **Two ids per lane:** `session_id` (live) for RPC/events; `db_session_id` for lineage.
2. **Collapse:** plugin writes `activate_session_id` → **`app.tsx` polls → `activateSession`** (not plugin-only `session.activate`). See [host-integration/COLLAPSE-ACTIVATE.md](./host-integration/COLLAPSE-ACTIVATE.md).
3. **Right-click** fork menu; terminal SGR fallback documented in MessageItem snippets.
4. **Phase** from `manifest.json`, not “history already has messages”.
5. **`useStream.ts`:** never `setSid(si.session_id)` from `session.info`.

## Open questions (defaults chosen)

1. Path A vs B → **B** for real UX.  
2. Upstream PRs → desirable, not done in this packaging pass.  
3. Distribution → **git repo** + install script.  
4. Tab name → **Schrödinger's Box**.

## Verification checklist

- [x] Plugin builds with herm (`bun run build`)
- [x] GitHub repo + release tags (0.2.0+)
- [x] INSTALL / COLLAPSE-ACTIVATE docs match implementation
- [ ] Optional: `HOST_PATCHES.md` with one-shot reapply script for Tier B
- [ ] Optional: upstream server.py patches as `.patch` files

## Skills + memory to read first

1. `herm-checkout-survives-updates` — autostash, session_id trap  
2. `herm-plugins` — plugin API  
3. This repo: **INSTALL.md**, **handoff.md**, **COLLAPSE-ACTIVATE.md**

## Run-it-again

```bash
cd C:/Users/tuanc/src && bun run build
herm   # or ~/bin/herm.ps1
```

## Lessons learned (don't repeat)

1. **`py_compile` ≠ deployed** — `git diff` upstream checkout after edits.  
2. **Read handoff before “fixing” activate** — architecture was already specified; regressions happen when host poll is dropped.  
3. **User caught** PATH B flicker, cross-session leak, merge/activate/session_id bugs — trust live testing.  
4. **Two session ids** — never mix live and DB key on `prompt.submit`.  
5. **Plugin-only `session.activate`** does not refresh Chat UI.

## Next session prompt (short)

> Read `F:\HermesVision\SchrodingersBox\handoff.md` and `INSTALL.md`. Schrödinger's Box plugin is on GitHub; live integration is `C:\Users\tuanc\src`. Tier B host patches are required for collapse transcript. Load `herm-checkout-survives-updates` if touching gateway `server.py`.