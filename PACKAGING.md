# Schrödinger's Box — GitHub plugin package

This folder is the **standalone repo** you publish to GitHub. It is **not** wired into herm until someone runs `scripts/install-to-herm.*`.

| Path | Purpose |
|------|---------|
| `plugin/` | Files copied into herm `src/` |
| `host-integration/` | Optional message-menu + `useStream` references |
| `scripts/` | Install helpers |
| `README.md` | User-facing install |

**Not included in the git package:** `.schrodinger/` runtime data (gitignored).

Your **live** herm integration remains `C:\Users\tuanc\src\` (fork with Tier B hooks).

After `git init` here, push to `herm-plugin-schrodingers-box` (replace `YOUR_USER` in README + package.json).