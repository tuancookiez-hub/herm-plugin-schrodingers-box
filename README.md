# Schrödinger's Box — Herm TUI plugin

[![License: MIT](https://img.shields.io/github/license/tuancookiez-hub/herm-plugin-schrodingers-box)](LICENSE) [![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)](plugin/) [![Hermes plugin](https://img.shields.io/badge/Hermes%20plugin-herm%20TUI-5E6AD2)](https://github.com/liftaris/herm) [![Release](https://img.shields.io/github/v/release/tuancookiez-hub/herm-plugin-schrodingers-box)](https://github.com/tuancookiez-hub/herm-plugin-schrodingers-box/releases) [![Last commit](https://img.shields.io/github/last-commit/tuancookiez-hub/herm-plugin-schrodingers-box/main)](https://github.com/tuancookiez-hub/herm-plugin-schrodingers-box/commits/main)

Optional **parallel lane compare** for [herm](https://github.com/liftaris/herm): fork the active chat into two real Hermes gateway sessions, run the same prompt on two models side-by-side, then **collapse** one timeline as the winner.

| | |
|---|---|
| **What this is** | A **herm** (OpenTUI) plugin — TypeScript compiled into your herm `dist/` |
| **What this is not** | A Hermes Agent Python plugin — `hermes update` does **not** remove or overwrite this |
| **Plugin id** | `schrodinger.box` |
| **Release** | [0.2.2](CHANGELOG.md) (docs) |

## Prerequisites

- [Bun](https://bun.sh) and a **herm source tree** ([liftaris/herm](https://github.com/liftaris/herm) or your fork)
- Hermes gateway running (normal herm setup)
- A **project directory** where you want fork state stored (see [Project root](#project-root))

## Install

### 1. Clone this repo

```bash
git clone https://github.com/tuancookiez-hub/herm-plugin-schrodingers-box.git
cd herm-plugin-schrodingers-box
```

### 2. Copy into herm `src/`

**Linux / macOS / Git Bash:**

```bash
chmod +x scripts/install-to-herm.sh
./scripts/install-to-herm.sh "$HOME/src"    # or path to your herm/src
```

**Windows PowerShell:**

```powershell
.\scripts\install-to-herm.ps1 -HermSrc "$env:USERPROFILE\src"
```

### 3. Register the plugin (once)

In `src/plugins/internal.ts`:

```ts
import schrodingerBox from "./bundled/schrodingers-box"

export const INTERNAL: ReadonlyArray<HermPlugin> = [
  // ...existing plugins,
  schrodingerBox,
]
```

The install script reminds you if this import is missing.

### 4. Build and run herm

```bash
cd ~/src   # herm root (parent of src/)
bun run build
herm       # or your launcher, e.g. ~/bin/herm.ps1
```

### 5. Host integration (Tier B — recommended)

**Collapse and fork menu need host patches**, not plugin-only install. See [INSTALL.md](INSTALL.md) and [host-integration/](host-integration/README.md).

| Need | Doc |
|------|-----|
| Fork menu + `forkSchrodinger` | `host-integration/README.md` |
| Chat transcript after collapse | [COLLAPSE-ACTIVATE.md](host-integration/COLLAPSE-ACTIVATE.md) — `app.tsx` poll → `activateSession` |
| `prompt.submit` after fork | `useStream.ts` guard in host-integration |
| Green ● Ready after Enter | [CHAT-SUBMIT-PARITY.md](host-integration/CHAT-SUBMIT-PARITY.md) |

Without Tier B you can open the tab via **Ctrl+K** only if `active.json` already exists from another session.

## How to use

### Project root

Fork metadata is written under **`.schrodinger/`** in your project (legacy: `.multiverse/`).

Herm walks up from **cwd** to find `.schrodinger/`, or use:

```bash
export SCHRODINGER_PROJECT_ROOT=/path/to/your/repo
```

On Windows, set that in your `herm.ps1` or user env.

### Workflow (with Tier B fork menu)

1. In **Chat**, get to the turn you want to branch from (user or assistant message).
2. **Right-click** the message → **Fork into Schrödinger's Box**.
3. herm opens the **Schrödinger's Box** tab (configure phase).
4. Pick **model for PATH A** and **PATH B**.
5. Type the **shared prompt** (multiline); blank uses fork default on Run. **Ctrl+R** or **Run both timelines**.
6. Watch both lanes stream in parallel.
7. When both finish, **arrow keys** focus a lane, **Enter** to collapse → Chat resumes on that branch.

### Workflow (plugin only, no host fork)

1. Ctrl+K → **Schrödinger's Box: open tab**
2. You need an existing `active.json` / group from a prior fork, or implement your own fork trigger (Tier B).

### Disable without uninstalling

Edit `~/.hermes/herm/tui.json`:

```json
{
  "plugin": {
    "enabled": {
      "schrodinger.box": false
    }
  }
}
```

Rebuild not required; restart herm.

## What gets installed

| This repo | → herm |
|-----------|--------|
| `plugin/schrodingers-box.tsx` | `src/plugins/bundled/schrodingers-box.tsx` |
| `plugin/utils/schrodinger-root.ts` | `src/utils/schrodinger-root.ts` |
| `plugin/utils/schrodinger-io.ts` | `src/utils/schrodinger-io.ts` |

The plugin includes: tab UI, `session.branch` / `prompt.submit` / streaming, collapse **signal** (`activate_session_id` in `active.json`), and `.schrodinger/` contract. **Chat reload on collapse is implemented in host `app.tsx`** (Tier B).

## Updating herm upstream

1. `git pull` on liftaris/herm (or rebase your fork).
2. Re-run `scripts/install-to-herm.*` to refresh plugin files.
3. Re-apply **Tier B** host patches if you use the message menu.
4. Re-read [`host-integration/CHAT-SUBMIT-PARITY.md`](host-integration/CHAT-SUBMIT-PARITY.md) if Chat feels sluggish after a herm merge — upstream may overwrite submit/busy fixes.
5. `bun run build`

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| “Could not find .schrodinger/” | `cd` to project root before `herm`, or set `SCHRODINGER_PROJECT_ROOT` |
| Lanes stuck on “thinking…” | Lane `session_id` must be the **live** id from `session.branch`, not DB key — use current plugin copy |
| Main chat stops accepting sends after fork | Apply `useStream` guard in `host-integration/` (no `setSid` from DB `session.info`) |
| Tab empty / wrong fork | Only one herm per `.schrodinger/` tree at a time; check `owner_process_pid` |
| Collapse lands in Chat but **missing new assistant message** | Tier B: `app.tsx` must poll `activate_session_id` and call **`activateSession`** — see [COLLAPSE-ACTIVATE.md](host-integration/COLLAPSE-ACTIVATE.md). Plugin-only `session.activate` is not enough. |
| Green ● Ready seconds after Enter | Tier B chat submit parity — [CHAT-SUBMIT-PARITY.md](host-integration/CHAT-SUBMIT-PARITY.md) |

| Plugin missing after build | Confirm `internal.ts` import + `grep schrodinger.box dist/index.js` |

## Repo layout

```
plugin/              # Tier A — install into herm
host-integration/    # Tier B — host patches + COLLAPSE-ACTIVATE, CHAT-SUBMIT-PARITY
scripts/             # install-to-herm.sh / .ps1
INSTALL.md           # tier table (authoritative)
handoff.md             # session continuity for agents
```

`herm-ui/` is a **legacy local snapshot** — not part of the published package; use `plugin/` + your herm fork instead.

## License

MIT — see [LICENSE](LICENSE)

## Support

<a href="https://ko-fi.com/tuandev"><img src="https://raw.githubusercontent.com/tuancookiez-hub/.github/main/assets/kofi.png" width="640" alt="Buy me a coffee: scan the code or click to open ko-fi.com/tuandev"></a>
