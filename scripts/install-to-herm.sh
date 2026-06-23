#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HERM_SRC="${1:?Usage: $0 /path/to/herm/src (parent of plugins/)}" 
if [[ ! -d "$HERM_SRC/plugins/bundled" ]]; then
  echo "error: $HERM_SRC/plugins/bundled not found" >&2
  exit 1
fi
cp "$ROOT/plugin/schrodingers-box.tsx" "$HERM_SRC/plugins/bundled/schrodingers-box.tsx"
mkdir -p "$HERM_SRC/utils"
cp "$ROOT/plugin/utils/schrodinger-root.ts" "$HERM_SRC/utils/"
cp "$ROOT/plugin/utils/schrodinger-io.ts" "$HERM_SRC/utils/"
echo "Copied plugin + utils into $HERM_SRC"
INTERNAL="$HERM_SRC/plugins/internal.ts"
if ! grep -q schrodingerBox "$INTERNAL" 2>/dev/null; then
  echo ""
  echo "Add to $INTERNAL:"
  echo '  import schrodingerBox from "./bundled/schrodingers-box"'
  echo "  // append schrodingerBox to INTERNAL array"
fi
echo "Next: cd $(dirname "$HERM_SRC") && bun run build"