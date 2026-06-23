# Multiverse Agamotto — master plan

> **Historical (2026-06-20).** Superseded by [README.md](./README.md), [INSTALL.md](./INSTALL.md), and [handoff.md](./handoff.md). Keep for archaeology only.

**Goal:** Fork a chat turn into **N parallel model paths**, compare **side-by-side in a dedicated Herm tab**, **you** pick (or stitch) — merge **one** answer back into Chat. **Not** MoA auto-judge.

**Repo:** `F:\HermesVision\SchrodingersBox` — all feature code here; survives `hermes update`.

---

## Product decisions (locked)

| Decision | Choice |
|----------|--------|
| Compare surface | **New top-level tab** “Eye of Agamotto” — not inline in chat |
| Sidebar | **Tab-local right rail** (fork session, branches, overhead) — Chat sidebar unchanged |
| Judge | **Human** — no default auto-rank router |
| Configure then run | User sets Path A/B models → **Continue** → both lanes run **at the same time** |
| Triggers | `eye of agamotto`, `multiverse`, `fork it`, `/multiverse` |
| Default lanes | Xiaomi `mimo-v2-flash` + MiniMax `MiniMax-M2.5` (overridable) |
| Hermes integration | Project plugin `./.hermes/plugins/schrodingers-box/` + `HERMES_ENABLE_PROJECT_PLUGINS=1` |
| Herm integration | `herm-ui/plugin/` symlinked into herm `src/plugins/bundled/` |

---

## User flow

```
Chat: user message (+ optional “eye of agamotto”)
  → plugin creates group + .multiverse/active.json (open_tab)
  → herm navigates to Eye of Agamotto tab

Tab: CONFIGURE (models per path)
  → Continue

Tab: RUNNING (two scroll columns, streaming in parallel)

Tab: COMPARE (←/→ focus, Tab diff, Enter merge)
  → resolve writes assistant message to parent session
  → navigate back to Chat
```

Detail + mockup mapping: **`herm-ui/DESIGN.md`** · gaps vs your image: **`herm-ui/MOCKUP-GAPS.md`**

---

## Data contract

```
.multiverse/
  active.json              # group_id, phase, open_tab, user_prompt, project_root
  groups/<id>/
    manifest.json
    prompt.txt
    lane-a/stream.md       # (or lane-0, lane-1)
    lane-b/stream.md
```

---

## Build phases

### Phase 0 — Scaffold ✅ (done)

- [x] Project plugin stub (`/multiverse`, keyword hook → `active.json`)
- [x] Launcher `scripts/hermes-multiverse.sh`
- [x] `herm-ui/DESIGN.md` + stub tab plugin (`configure` / `running` / `compare` UI skeleton)
- [x] README + `.env.example`

### Phase 1 — Real herm tab + fork from Chat (revised: fork from Message Actions) ✅

- [x] Drop `agamotto.tsx` into `~/src/plugins/bundled/`, register in `internal.ts`
- [x] Plugin registers `Eye of Agamotto` route + `multiverse.agamotto.open` command
- [x] **v2: no chat keyword triggers** — fork only from "Message Actions" modal
- [x] `dialogs/message.tsx` adds "Fork into Eye of Agamotto" option (assistant messages only)
- [x] `app.tsx` `forkMultiverse` callback: branch session → pick Path A model → pick Path B model → write `.multiverse/active.json` with `parent_session_id` (original pre-branch session) → activates branched session
- [x] Tab reads `active.json` + per-lane `stream.md` (500 ms)
- [x] Tab "Run in parallel" button spawns `scripts/lane_runner.py` via `Bun.spawn`
- [x] Side-by-side `<scrollbox>` panes, `←/→` focus, `Enter` merge
- [x] Merge writes `resolve.json` (lane text + parent_session_id), Python poller injects into ORIGINAL session
- [x] Launcher exports `MULTIVERSE_PROJECT_ROOT` so plugin finds state
- [x] Bundles clean (`bun build`)

### Phase 1b — Python resolve poller (de-scoped from user-facing flow) ✅

- [x] `scripts/resolve_poller.py` watches `resolve.json`, calls `session.inject_message` on ORIGINAL `parent_session_id`
- [x] `.hermes/plugins/schrodingers-box/__init__.py` runs only the poller (no chat triggers)

### Phase 2 — Merge back to Chat

- [ ] **Enter** on focused path → write chosen text as next **assistant** message on parent session
- [ ] Mark group `resolved`; clear or archive `active.json`
- [ ] Chat shows one line during run: `⑂ Eye of Agamotto: 2/2 lanes…`

### Phase 3 — Cost & polish

- [ ] Cancel non-selected lanes on merge (stop token burn)
- [ ] Tab diff view
- [ ] Optional **deep** mode (full agent + tools per lane)
- [ ] Gateway RPC optional: `multiverse.start` / `status` / `resolve` (replace file polling)

### Phase 4 — Later

- [ ] 3+ lanes, stitch UI (paragraph pick from A + B)
- [ ] `hermes --tui` (Ink) if needed — same gateway contract
- [ ] Stream cancel-as-you-pick in herm

---

## What not to do

- Patch `%LOCALAPPDATA%/hermes/hermes-agent` for this feature
- Stream two full assistants into main chat timeline
- Default MoA-style auto-rank as “selected” path
- Rely on unmounted herm slots (`sidebar_content`) for compare UI — use **Route tab**

---

## Docs map

| File | Contents |
|------|----------|
| **PLAN.md** (this file) | Phases, decisions, checklist |
| `README.md` | Quick start, survives-update |
| `herm-ui/DESIGN.md` | Tab screens, layout, keyboard |
| `herm-ui/README.md` | Symlink into herm |

---

## Next action (recommended)

**Phase 1:** Wire **Continue** → parallel lite lane runners + herm tab file polling so you can **see two real streams side-by-side**.

---

*Last updated: 2026-06-20*