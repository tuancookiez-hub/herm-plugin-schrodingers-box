# Install (legacy pointer)

**Use [README.md](./README.md)** for the GitHub standalone plugin flow.

## Tiers

1. **Plugin only** — `scripts/install-to-herm.ps1` → register in `internal.ts` → `bun run build`. Tab + collapse work without `app.tsx` changes.
2. **Full UX** — also apply `host-integration/` (message fork menu, `useStream` guard).

Hermes Python updates do not remove this plugin. **liftaris/herm** updates may require reinstalling `plugin/` and re-applying optional host hooks.

**Reference herm commits:** `b5f5ea2` (plugin hardening), `61646e4` (Win entry), plus activate-in-plugin (post-packaging).